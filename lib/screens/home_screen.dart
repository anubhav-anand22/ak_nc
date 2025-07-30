import 'package:ak_nc/components/NCMainItem.dart';
import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/utils/models/nc_obj.dart';
import 'package:ak_nc/utils/models/scrapper_basic_obj.dart';
import 'package:flutter/material.dart';
import '../utils/scrappers/manga/manga_park/main.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ValueNotifier<List<NCObj>> ncList = ValueNotifier([]);
  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();

  Future<void> loadInitData() async {
    ncList.value = await DatabaseProvider.appDatabase.getNCList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _refreshController.requestRefresh();
      _refreshKey.currentState?.show();
      loadInitData();
    });
  }

  Future<void> _triggerRefresh() async {
    await loadInitData();
  }

  @override
  Widget build(BuildContext context) {
    int columns = 3;
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              _refreshKey.currentState?.show();
              _triggerRefresh();
              // Handle press
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        key: _refreshKey,
        onRefresh: _triggerRefresh,
        child: ValueListenableBuilder(
          valueListenable: ncList,
          builder: (context, ncList, _) {
            return GridView.count(
              crossAxisCount: columns,
              childAspectRatio: 0.5,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              padding: EdgeInsets.all(10),
              children: [
                ...List.generate(ncList.length, (index) {
                  print(ncList[index].title);
                  // return Text(ncList.value[index].title);
                  return NCMainItem(ncObj: ncList[index]);
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}
