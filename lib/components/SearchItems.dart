import 'package:flutter/material.dart';
import 'package:ak_nc/utils/abstract_class/Scrapper.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';

class SearchItems extends StatefulWidget {
  final Scrapper scrapper;
  final String searchQuery;
  final ValueNotifier<bool> shouldScrapperSearch;

  const SearchItems({
    super.key,
    required this.scrapper,
    required this.searchQuery,
    required this.shouldScrapperSearch,
  });

  @override
  State<SearchItems> createState() => _SearchItemsState();
}

class _SearchItemsState extends State<SearchItems> {
  List<Scrapper_basic_obj> searchResults = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    // Listen for search trigger
    widget.shouldScrapperSearch.addListener(() {
      if (widget.shouldScrapperSearch.value) {
        triggerSearch();
      }
    });
  }

  Future<void> triggerSearch() async {
    setState(() => isLoading = true);

    try {
      final results = await widget.scrapper.getLatest(); // or getSearch(widget.searchQuery)
      setState(() => searchResults = results);
    } catch (e) {
      print("Search error: $e");
    } finally {
      setState(() => isLoading = false);
      widget.shouldScrapperSearch.value = false; // reset trigger
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return Center(child: CircularProgressIndicator());

    if (searchResults.isEmpty) return Text("No results yet.");

    return ListView.builder(
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final item = searchResults[index];
        return ListTile(
          title: Text(item.name),
          subtitle: Text(item.link),
          leading: Image.network(item.thumbnail, width: 40, height: 40),
        );
      },
    );
  }
}
