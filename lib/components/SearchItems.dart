import 'package:ak_nc/components/ImageTileCard.dart';
import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
import 'package:ak_nc/utils/helperFn/showConfirmationDialog.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:flutter/material.dart';
import 'package:ak_nc/utils/abstract_class/Scrapper.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:ak_nc/screens/info_screen.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:url_launcher/url_launcher.dart';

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
        return Stack(
          children: [
            Container(
              width: 120, // <-- Constrain width to avoid infinite constraints
              margin: const EdgeInsets.all(8),
              child: ImageTitleCard(
                referer: "${widget.scrapper.baseUrl}/",
                imageUrl: item.thumbnail,
                title: item.name,
                onTap: () async {
                  if (item.isRedirect == true) {
                    final a = await showConfirmationDialog(
                      context: context,
                      title: "External link",
                      subTitle:
                          "Either copy or open the link (Brave browser is recommended).",
                      confirmBtnTxt: "Open",
                      cancelBtnTxt: "Copy link",
                    );
                    if (a == null) return;
                    if (a) {
                      await launchUrl(
                        Uri.parse(item.link),
                        mode: LaunchMode.externalApplication,
                      );
                    } else {
                      await Clipboard.setData(ClipboardData(text: item.link));
                      Fluttertoast.showToast(msg: "Copied url ✅");
                    }
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InfoScreen(simpleInitData: item),
                      ),
                    );
                  }
                },
              ),
              // child: ListTile(
              //   title: Text(item.name, overflow: TextOverflow.ellipsis),
              //   subtitle: Text(item.link, overflow: TextOverflow.ellipsis),
              //   leading: Image.network(item.thumbnail, width: 40, height: 40),
              // ),
            ),
            Positioned(
              top: 15,
              left: 15,
              child: Column(
                children: [
                  item.isRedirect == true
                      ? Card(
                          color: Colors.red,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 10,
                            ),
                            child: Text(
                              " R ",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        )
                      : SizedBox.shrink(),
                ],
              ),
            ),
          ],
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
