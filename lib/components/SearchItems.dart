import 'package:ak_nc/components/ImageTileCard.dart';
import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/theme/app_colors.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
import 'package:ak_nc/utils/helperFn/showConfirmationDialog.dart';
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
  bool isFav = false;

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

    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final item = searchResults[index];
        print(item.thumbnail);
        return SearchItem(
          item: item,
          referer: "${widget.scrapper.baseUrl}/",
          appColors: appColors,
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

class SearchItem extends StatefulWidget {
  final Scrapper_basic_obj item;
  final String referer;
  final AppColors appColors;

  const SearchItem({
    super.key,
    required this.item,
    required this.referer,
    required this.appColors,
  });

  @override
  State<SearchItem> createState() => _SearchItemState();
}

class _SearchItemState extends State<SearchItem> {
  bool isFav = false;

  void _checkIfFav() async {
    final f = await DatabaseProvider.appDatabase.getIsNCFavByLink(
      widget.item.link,
    );
    setState(() {
      isFav = f;
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkIfFav();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 120, // <-- Constrain width to avoid infinite constraints
          margin: const EdgeInsets.all(8),
          child: ImageTitleCard(
            referer: widget.referer,
            imageUrl: widget.item.thumbnail,
            title: widget.item.name,
            onTap: () async {
              if (widget.item.isRedirect == true) {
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
                    Uri.parse(widget.item.link),
                    mode: LaunchMode.externalApplication,
                  );
                } else {
                  await Clipboard.setData(
                    ClipboardData(text: widget.item.link),
                  );
                  Fluttertoast.showToast(msg: "Copied url ✅");
                }
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InfoScreen(simpleInitData: widget.item),
                  ),
                );
              }
            },
          ),
          // child: ListTile(
          //   title: Text(widget.item.name, overflow: TextOverflow.ellipsis),
          //   subtitle: Text(widget.item.link, overflow: TextOverflow.ellipsis),
          //   leading: Image.network(widget.item.thumbnail, width: 40, height: 40),
          // ),
        ),
        Positioned(
          top: 15,
          left: 15,
          child: Column(
            children: [
              widget.item.isRedirect == true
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

              isFav
                  ? Card(
                      color: widget.appColors.primary,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 10,
                        ),
                        child: Icon(
                          Icons.favorite,
                          color: widget.appColors.primaryTxt,
                        ),
                      ),
                    )
                  : SizedBox.shrink(),
            ],
          ),
        ),
      ],
    );
  }
}
