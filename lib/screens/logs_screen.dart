import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
import 'package:ak_nc/utils/helperFn/showConfirmationDialog.dart';
import 'package:flutter/material.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  ValueNotifier<List<String>> logList = ValueNotifier([]);
  List<String> ids = [];
  PersistentLogger? logger;

  void loadLogs() async {
    logger = await PersistentLogger.create(debugMode: true);
    logList.value = await logger?.getLogs() ?? [];
    final id = logger?.addEventListener((String log) {
      logList.value = [log, ...logList.value];
    });
    if(id != null) {
      ids.add(id);
    }
  }

  @override
  void initState() {
    loadLogs();
    super.initState();
  }

  @override
  void dispose() {
    for(var id in ids) {
      logger?.removeEventListener(id);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Logs"),
        actions: [
          IconButton(onPressed: loadLogs, icon: Icon(Icons.refresh)),
          IconButton(
            onPressed: () {
              String s = "Test";
              logger?.info(s);
            },
            icon: Icon(Icons.add),
          ),
          IconButton(
            onPressed: () async {
              bool? shouldClear = await showConfirmationDialog(
                context: context,
                confirmBtnTxt: "Clear",
                title: "Clear logs",
              );

              if (shouldClear == true) {
                logger?.clearLogs();
                logList.value = [];
              }
            },
            icon: Icon(Icons.delete),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: logList,
        builder: (context, logListS, _) {
          return ListView(
            children: [
              ...List.generate(logListS.length, (index) {
                List<String> log = logListS[index].split("<SPL>").map((e) => e.trim()).toList();
                // print(log);
                // return Text("OK");
                return ListTile(
                  title: Text(
                    log.elementAtOrNull(0) ?? "<NO TITLE>",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(log.elementAtOrNull(1) ?? "<NO SUB_TITLE>", style: TextStyle(fontSize: 14)),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
