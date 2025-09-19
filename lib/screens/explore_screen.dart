import 'package:ak_nc/components/SearchItems.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/abstract_class/Scrapper.dart';
import 'package:ak_nc/utils/enum/LatestPopular.dart';
import 'package:ak_nc/utils/helperFn/showEnumPicker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/enum/MainNCTypes.dart';
import './LatestOrPupular.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  _ExploreScreenState createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  bool _isSearching = false;
  bool _shouldScrapperSearch = false;
  String _searchQuery = "";
  MainNCTypes _selectedMainNCType = MainNCTypes.NOVEL;
  final TextEditingController _searchController = TextEditingController();
  List<String> pinnedScrapperList = [];

  SharedPreferences? pref;

  void loadPinnedScrapperList() async {
    pref ??= await SharedPreferences.getInstance();

    final list = pref?.getStringList("PINNED_SCRAPPER_LIST");

    if (list != null) {
      setState(() {
        pinnedScrapperList = list;
      });
    }
  }

  void _startSearch() {
    final filteredList =
        scrappersArr[_selectedMainNCType]
            ?.where((e) => pinnedScrapperList.contains(e.scrapperId))
            .toList() ??
        [];

    if (filteredList.isEmpty) {
      Fluttertoast.showToast(
        msg: "No scrapper is pinned",
        backgroundColor: Colors.red,
        textColor: Colors.white,
        gravity: ToastGravity.CENTER,
      );
      return;
    }
    setState(() {
      _shouldScrapperSearch = false;
      _isSearching = true;
      _searchQuery = "";
    });
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
  }

  void _showMainNCTypePicker(BuildContext context) async {
    setState(() {
      _shouldScrapperSearch = false;
      _isSearching = false;
      _searchQuery = "";
    });
    _searchController.clear();
    final selected = await showEnumPicker<MainNCTypes>(
      context: context,
      title: "Select NC type",
      enumValues: MainNCTypes.values,
    );

    if (selected != null) {
      setState(() {
        _selectedMainNCType = selected;
        _searchQuery = "";
      });
    }
  }

  void _onEditComplete() async {
    _stopSearch();
    setState(() {
      _shouldScrapperSearch = true;
    });
  }

  void _showLatestPopularMenu(BuildContext context, Offset offset) async {
    final selected = await showEnumPicker<LatestPopularEnum>(
      context: context,
      title: "Select NC type",
      enumValues: LatestPopularEnum.values,
    );

    if (!context.mounted) return;

    if (selected != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => Latestorpupular(type: selected)),
      );
    }
  }

  void togglePinned(Scrapper scrapper) async {
    bool isPinned = pinnedScrapperList.contains(scrapper.scrapperId);

    final list = [...pinnedScrapperList];

    if (isPinned) {
      list.removeWhere((e) => e == scrapper.scrapperId);
    } else {
      list.add(scrapper.scrapperId);
    }

    setState(() {
      pinnedScrapperList = list;
    });

    pref ??= await SharedPreferences.getInstance();

    pref?.setStringList("PINNED_SCRAPPER_LIST", pinnedScrapperList);
  }

  @override
  void initState() {
    super.initState();
    loadPinnedScrapperList();
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double headerHeight = kToolbarHeight; // AppBar height
    final double bottomTabHeight = kBottomNavigationBarHeight;

    final double maxHeight = screenHeight - headerHeight - bottomTabHeight;

    List<Scrapper> currentScrappers = scrappersArr[_selectedMainNCType] ?? [];
    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;

    final filteredList =
        scrappersArr[_selectedMainNCType]
            ?.where((e) => pinnedScrapperList.contains(e.scrapperId))
            .toList() ??
        [];

    return PopScope(
      canPop: !_shouldScrapperSearch,
      onPopInvokedWithResult: (didPop, result) {
        if (_shouldScrapperSearch) {
          setState(() {
            _shouldScrapperSearch = false;
            _searchQuery = "";
          }); // cancel pop
        }
      },

      child: Scaffold(
        appBar: AppBar(
          title: _isSearching
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  onEditingComplete: _onEditComplete,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    border: InputBorder.none,
                  ),
                  // style: TextStyle(color: Colors.white),
                )
              : Text(
                  _searchQuery.isEmpty
                      ? 'Explore ${_selectedMainNCType.name.toLowerCase()}'
                      : _searchQuery,
                ),
          // : Text('Explore ${_selectedMainNCType.name.toLowerCase()}'),
          actions: [
            _isSearching
                ? IconButton(icon: Icon(Icons.close), onPressed: _stopSearch)
                : IconButton(icon: Icon(Icons.search), onPressed: _startSearch),
            IconButton(
              icon: Icon(Icons.filter_alt),
              onPressed: () {
                // final RenderBox renderBox = context.findRenderObject() as RenderBox;
                // final Offset offset = renderBox.localToGlobal(Offset.zero);
                _showMainNCTypePicker(context);
              },
            ),
            IconButton(
              icon: Icon(Icons.more_vert),
              onPressed: () {
                final RenderBox renderBox =
                    context.findRenderObject() as RenderBox;
                final Offset offset = renderBox.localToGlobal(Offset.zero);
                _showLatestPopularMenu(context, offset);
              },
            ),
          ],
        ),
        body: SizedBox(
          height: maxHeight,
          child:
              _shouldScrapperSearch &&
                  scrappersArr[_selectedMainNCType]!.isNotEmpty
              ? (ListView(
                  children: [
                    ...List.generate(filteredList.length, (index) {
                      final childList = filteredList[index];
                      // final childList =
                      //     scrappersArr[_selectedMainNCType]![index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text(
                              childList.scrapperDisplayName,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          SizedBox(
                            height:
                                250, // ⬅️ Constrain height for horizontal list
                            child: SearchItems(
                              scrapper: childList,
                              searchQuery: _searchQuery,
                            ),
                            // child: ListView.builder(
                            //   scrollDirection: Axis.horizontal,
                            //   itemCount: childList.length,
                            //   itemBuilder: (context, i) => Container(
                            //     width: 100,
                            //     margin: EdgeInsets.all(8),
                            //     color: Colors.blue[200],
                            //     child: Center(child: Text(childList[i])),
                            //   ),
                            // ),
                          ),
                        ],
                      );
                    }),
                  ],
                ))
              // : SizedBox.shrink(),
              : (ListView.builder(
                  itemCount: currentScrappers.length,
                  itemBuilder: (context, index) {
                    Scrapper scrapper = currentScrappers[index];
                    return ListTile(
                      title: Text(scrapper.scrapperDisplayName),
                      leading: CachedNetworkImage(
                        httpHeaders: {
                          "Referer": "${scrapper.baseUrl}/",
                          "User-Agent":
                              "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36",
                          "Accept":
                              "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7",
                        },
                        width: 40,
                        height: 40,
                        imageUrl: scrapper.thumbnail,
                        progressIndicatorBuilder: (context, url, downloadProgress) {
                          return Padding(
                            padding: EdgeInsetsGeometry.symmetric(
                              vertical: 5,
                              horizontal: 5,
                            ),
                            child: Column(
                              children: [
                                CircularProgressIndicator(
                                  value: downloadProgress.progress,
                                ),
                                Text(
                                  '${((downloadProgress.progress ?? 0) * 100).toStringAsFixed(0)}%',
                                ),
                              ],
                            ),
                          );
                        },
                        errorWidget: (context, url, error) => Icon(Icons.error),
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          togglePinned(scrapper);
                        },
                        icon: Icon(
                          pinnedScrapperList.contains(scrapper.scrapperId)
                              ? Icons.push_pin
                              : Icons.push_pin_outlined,
                          color: appColors.txt,
                        ),
                      ),
                      // leading: ProgressiveImage(
                      //   url: scrapper.thumbnail,
                      //   width: 60,
                      //   height: 60,
                      //   loaderVPadding: 10,
                      // ),
                      // leading: Image.network(
                      //   scrapper.thumbnail,
                      //   width: 60,
                      //   height: 60,
                      //   headers: {
                      //     "User-Agent":
                      //         'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/138.0.0.0 Safari/537.36',
                      //   },
                      // ),
                    );
                  },
                )),
        ),
        // body: Column(
        //   crossAxisAlignment: CrossAxisAlignment.start,
        //   // children: [],
        //   children: _shouldScrapperSearch
        //       ? (scrappersArr[_selectedMainNCType]!
        //             .map(
        //               (scrapper) => SearchItems(
        //                 scrapper: scrapper,
        //                 searchQuery: _searchQuery,
        //               ),
        //             )
        //             .toList()
        //             .cast<Widget>())
        //       : [],
        // ),
      ),
    );
  }
}
