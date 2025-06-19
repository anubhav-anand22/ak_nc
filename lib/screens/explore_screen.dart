import 'package:ak_nc/components/SearchItems.dart';
import 'package:ak_nc/utils/enum/LatestPopular.dart';
import 'package:ak_nc/utils/helperFn/showEnumPicker.dart';
import 'package:flutter/material.dart';
import 'package:ak_nc/utils/scrappers/main.dart';
import '../utils/enum/MainNCTypes.dart';
import './LatestOrPupular.dart';

class ExploreScreen extends StatefulWidget {
  @override
  _ExploreScreenState createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  bool _isSearching = false;
  final ValueNotifier<bool> _shouldScrapperSearch = ValueNotifier(false);
  String _searchQuery = "";
  MainNCTypes _selectedMainNCType = MainNCTypes.NOVEL;
  final TextEditingController _searchController = TextEditingController();

  void _startSearch() {
    setState(() {
      _isSearching = true;
      _searchQuery = "";
      // _shouldScrapperSearch = false;
    });
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
  }

  void _showMainNCTypePicker(BuildContext context) async {
    final selected = await showEnumPicker<MainNCTypes>(
      context: context,
      title: "Select NC type",
      enumValues: MainNCTypes.values,
    );

    if (selected != null) {
      _selectedMainNCType = selected;
    }
  }

  void _onEditComplete() async {
    _stopSearch();
    print("Setting shouldscrappersearch to true");
    _shouldScrapperSearch.value = true;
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

  @override
  Widget build(BuildContext context) {
    _shouldScrapperSearch.addListener(() {
      print("val: ${_shouldScrapperSearch.value}");
    });
    return ValueListenableBuilder(
      valueListenable: _shouldScrapperSearch,
      builder: (context, shouldScrapperSearch, child) {
        return PopScope(
          canPop: !shouldScrapperSearch,
          onPopInvokedWithResult: (didPop, result) {
            if (shouldScrapperSearch) {
              _shouldScrapperSearch.value = false;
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
                        _searchQuery = value;
                        print(value);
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
                    ? IconButton(
                        icon: Icon(Icons.close),
                        onPressed: _stopSearch,
                      )
                    : IconButton(
                        icon: Icon(Icons.search),
                        onPressed: _startSearch,
                      ),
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
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: scrappersArr[_selectedMainNCType]!
                  .map(
                    (scrapper) => SearchItems(
                      shouldScrapperSearch: _shouldScrapperSearch,
                      scrapper: scrapper,
                      searchQuery: _searchQuery,
                    ),
                  )
                  .toList()
                  .cast<Widget>(),
            ),
          ),
        );
      },
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return PopScope(
  //     canPop: !_shouldScrapperSearch.value,
  //     onPopInvokedWithResult: (didPop, result) {
  //       if (_shouldScrapperSearch.value) {
  //         _shouldScrapperSearch.value = false;
  //         result.preventDefault(); // cancel pop
  //       }
  //     },

  //     child: Scaffold(
  //       appBar: AppBar(
  //         title: _isSearching
  //             ? TextField(
  //                 controller: _searchController,
  //                 autofocus: true,
  //                 onEditingComplete: _onEditComplete,
  //                 onChanged: (value) {
  //                   _searchQuery = value;
  //                 },
  //                 decoration: InputDecoration(
  //                   hintText: 'Search...',
  //                   border: InputBorder.none,
  //                 ),
  //                 // style: TextStyle(color: Colors.white),
  //               )
  //             : Text(
  //                 _searchQuery.isEmpty
  //                     ? 'Explore ${_selectedMainNCType.name.toLowerCase()}'
  //                     : _searchQuery,
  //               ),
  //         // : Text('Explore ${_selectedMainNCType.name.toLowerCase()}'),
  //         actions: [
  //           _isSearching
  //               ? IconButton(icon: Icon(Icons.close), onPressed: _stopSearch)
  //               : IconButton(icon: Icon(Icons.search), onPressed: _startSearch),
  //           IconButton(
  //             icon: Icon(Icons.filter_alt),
  //             onPressed: () {
  //               // final RenderBox renderBox = context.findRenderObject() as RenderBox;
  //               // final Offset offset = renderBox.localToGlobal(Offset.zero);
  //               _showMainNCTypePicker(context);
  //             },
  //           ),
  //           IconButton(
  //             icon: Icon(Icons.more_vert),
  //             onPressed: () {
  //               final RenderBox renderBox =
  //                   context.findRenderObject() as RenderBox;
  //               final Offset offset = renderBox.localToGlobal(Offset.zero);
  //               _showLatestPopularMenu(context, offset);
  //             },
  //           ),
  //         ],
  //       ),
  //       body: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: scrappersArr[_selectedMainNCType]!
  //             .map(
  //               (scrapper) => SearchItems(
  //                 shouldScrapperSearch: _shouldScrapperSearch,
  //                 scrapper: scrapper,
  //                 searchQuery: _searchQuery,
  //               ),
  //             )
  //             .toList()
  //             .cast<Widget>(),
  //       ),
  //     ),
  //   );
  // }
}
