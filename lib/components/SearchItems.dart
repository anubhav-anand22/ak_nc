import 'package:ak_nc/components/ImageTileCard.dart';
import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
import 'package:flutter/material.dart';
import 'package:ak_nc/utils/abstract_class/Scrapper.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:ak_nc/screens/info_screen.dart';

class SearchItems extends StatefulWidget {
  final Scrapper scrapper;
  final String searchQuery;

  const SearchItems({
    super.key,
    required this.scrapper,
    required this.searchQuery,
  });

  @override
  State<SearchItems> createState() => _SearchItemsState();
}

class _SearchItemsState extends State<SearchItems> {
  List<Scrapper_basic_obj> searchResults = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    triggerSearch();
  }

  Future<void> triggerSearch() async {
    setState(() => isLoading = true);
    final logger = await PersistentLogger.create(debugMode: true);

    try {
      final results = await widget.scrapper.search(
        widget.searchQuery,
      ); // or getSearch(widget.searchQuery)
      setState(() => searchResults = results);
    } catch (e) {
      // print("Search error: $e");
      logger.error("Search error :$e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return Center(child: CircularProgressIndicator());

    if (searchResults.isEmpty) return Text("No results yet.");

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final item = searchResults[index];
        print(item.thumbnail);
        return Container(
          width: 120, // <-- Constrain width to avoid infinite constraints
          margin: const EdgeInsets.all(8),
          child: ImageTitleCard(
            imageUrl: item.thumbnail,
            title: item.name,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InfoScreen(simpleInitData: item),
                ),
              );
            },
          ),
          // child: ListTile(
          //   title: Text(item.name, overflow: TextOverflow.ellipsis),
          //   subtitle: Text(item.link, overflow: TextOverflow.ellipsis),
          //   leading: Image.network(item.thumbnail, width: 40, height: 40),
          // ),
        );
        // return ListTile(
        //   title: Text(item.name),
        //   subtitle: Text(item.link),
        //   leading: Image.network(item.thumbnail, width: 40, height: 40),
        // );
      },
    );
  }
}
