import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/screens/logs_screen.dart';
import 'package:ak_nc/theme/app_colors.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/const/disclaimer.dart';
import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
import 'package:ak_nc/utils/helperFn/checkForUpdate.dart';
import 'package:ak_nc/utils/helperFn/exportData.dart';
import 'package:ak_nc/utils/helperFn/importData.dart';
import 'package:ak_nc/utils/helperFn/shareQrDialog.dart';
import 'package:ak_nc/utils/helperFn/showConfirmationDialog.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  // final logger = PersistentLogger();

  PersistentLogger? logger;
  bool askForUpdateDownloadAtStartup = false;

  Future<void> clearCache(BuildContext context) async {
    bool? result = await showConfirmationDialog(context: context);
    if (result == true) {
      // await DatabaseProvider.tmpDatabase.clearCache();
      await DatabaseProvider.appDatabase.clearCache();
      final tempDir = await getTemporaryDirectory();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
        logger?.info("✅ Cache cleared.");
      }
      // final baseDir = await getApplicationDocumentsDirectory();
      // final tmpImgDirPath = '${baseDir.path}/tmpImgFolder';
      // final tmpImgDir = Directory(tmpImgDirPath);
      // await tmpImgDir.delete(recursive: true);
    }
  }

  @override
  void initState() {
    PersistentLogger.create(debugMode: true).then((l) {
      logger = l;
    });
    SharedPreferences.getInstance().then((prefs) {
      bool? ask = prefs.getBool("ASK_FOR_UPDATE_AGAIN");
      if (ask == null) {
        prefs.setBool("ASK_FOR_UPDATE_AGAIN", true);
        ask = true;
      }
      setState(() {
        askForUpdateDownloadAtStartup = ask!;
      });
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;
    return Scaffold(
      appBar: AppBar(title: Text('Setting')),
      body: Center(
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Disclaimer: $disclaimer",
                    style: TextStyle(
                      color: appColors.txt,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            SettingBtnTile(
              appColors: appColors,
              txt: "Open log",
              iconData: Icons.open_in_new,
              onClick: () async {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LogScreen()),
                );
              },
            ),
            SettingBtnTile(
              appColors: appColors,
              txt: "Check for update",
              iconData: Icons.system_update,
              onClick: () => checkForUpdate(
                ctx: context,
                checkForUserNoAskPreference: false,
              ),
            ),
            SettingBtnTile(
              appColors: appColors,
              txt: "Check for update at startup",
              iconData: askForUpdateDownloadAtStartup
                  ? Icons.check
                  : Icons.close,
              onClick: () {
                bool val = !askForUpdateDownloadAtStartup;
                setState(() {
                  askForUpdateDownloadAtStartup = val;
                });
                SharedPreferences.getInstance().then((prefs) {
                  prefs.setBool("ASK_FOR_UPDATE_AGAIN", val);
                });
              },
            ),
            SettingBtnTile(
              appColors: appColors,
              txt: "Share",
              iconData: Icons.share,
              onClick: () => shareQrDialog(appColors, context),
            ),
            SettingBtnTile(
              appColors: appColors,
              txt: "Export",
              iconData: Icons.file_upload_outlined,
              onClick: exportData,
            ),
            SettingBtnTile(
              appColors: appColors,
              txt: "Import",
              iconData: Icons.file_download_outlined,
              onClick: () async {
                bool? result = await showConfirmationDialog(
                  context: context,
                  subTitle:
                      "This action is permanent and can change the library permanently",
                );
                if (result == true) {
                  importData();
                }
              },
            ),
            SettingBtnTile(
              appColors: appColors,
              txt: "Clear log",
              iconData: Icons.delete_forever_outlined,
              isDanger: true,
              onClick: logger?.clearLogs,
            ),
            SettingBtnTile(
              appColors: appColors,
              txt: "Compact database",
              iconData: Icons.compress,
              onClick: () async {
                try {
                  final orphansDeleted = await DatabaseProvider
                      .appDatabase
                      .cleanOrphanedFiles();
                  await DatabaseProvider.appDatabase.compactDatabase();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Database compacted ✅ ($orphansDeleted orphaned files removed)',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  print(e);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error compacting: $e')),
                    );
                  }
                }
              },
            ),
            SettingBtnTile(
              appColors: appColors,
              txt: "Clear cache",
              iconData: Icons.delete_forever_outlined,
              onClick: () => clearCache(context),
              isDanger: true,
            ),
            SettingBtnTile(
              appColors: appColors,
              txt: "Clear database",
              iconData: Icons.delete_forever_outlined,
              onClick: () async {
                bool? result = await showConfirmationDialog(
                  context: context,
                  subTitle:
                      "This action is permanent and will clear the library",
                );
                if (result == true) {
                  await DatabaseProvider.appDatabase.clearDb();
                  // await DatabaseProvider.tmpDatabase.clearDb();
                }
              },
              isDanger: true,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: TextButton(
                onPressed: () async {
                  await launchUrl(
                    Uri.parse("https://github.com/anubhav-anand22"),
                    mode: LaunchMode.externalApplication,
                  );
                },
                child: Text(
                  "Developed by Anubhav Anand\nhttps://github.com/anubhav-anand22",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 8,
                    fontFamily: "monospace",
                    color: appColors.txt,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingBtnTile extends StatefulWidget {
  final String txt;
  final AppColors appColors;
  final String? btnTxt;
  final IconData? iconData;
  final Function()? onClick;
  final Function()? onLongPress;
  final bool? isDanger;
  const SettingBtnTile({
    super.key,
    required this.txt,
    required this.appColors,
    this.btnTxt,
    this.iconData,
    this.onClick,
    this.onLongPress,
    this.isDanger,
  });

  @override
  State<SettingBtnTile> createState() => _SettingBtnTileState();
}

class _SettingBtnTileState extends State<SettingBtnTile> {
  bool isLoading = false;

  void fH(dynamic Function()? cb) async {
    try {
      if (isLoading) return;
      setState(() {
        isLoading = true;
      });
      if (cb != null) await cb();
    } catch (e) {
      print(e);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(widget.txt),
      trailing: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: widget.isDanger == true
              ? widget.appColors.danger
              : widget.appColors.primary,
        ),
        onPressed: () => fH(widget.onClick),
        onLongPress: () => fH(widget.onLongPress),
        child: isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: widget.appColors.primaryTxt,
                ),
              )
            : widget.btnTxt == null
            ? widget.iconData == null
                  ? null
                  : Icon(widget.iconData, color: widget.appColors.primaryTxt)
            : Text(
                widget.btnTxt!,
                style: TextStyle(color: widget.appColors.primaryTxt),
              ),
      ),
      // trailing: ElevatedButton(
      //   onPressed: () => fH(widget.onClick),
      //   child: widget.btnTxt == null
      //       ? widget.iconData == null
      //             ? null
      //             : Icon(widget.iconData, color: widget.appColors.primaryTxt)
      //       : Text(
      //           widget.btnTxt ?? "",
      //           style: TextStyle(color: widget.appColors.primaryTxt),
      //         ),
      // ),
      // trailing: InkWell(
      //   onTap: () => fH(widget.onClick),
      //   onDoubleTap: () => fH(widget.onDoubleClick),
      //   onLongPress: () => fH(widget.onLongPress),
      //   // child: Opacity(
      //   //   opacity: isLoading ? 0.5 : 1,
      //   //   child: Container(
      //   //     padding: EdgeInsets.all(8),
      //   //     width: 50,
      //   //     decoration: BoxDecoration(
      //   //       color: widget.isDanger == true
      //   //           ? widget.appColors.danger
      //   //           : widget.appColors.primary, // background color
      //   //       borderRadius: BorderRadius.circular(8), // rounded corners
      //   //     ),
      //   //     child: widget.btnTxt == null
      //   //         ? widget.iconData == null
      //   //               ? null
      //   //               : Icon(
      //   //                   widget.iconData,
      //   //                   color: widget.appColors.primaryTxt,
      //   //                 )
      //   //         : Text(
      //   //             "",
      //   //             style: TextStyle(color: widget.appColors.primaryTxt),
      //   //           ),
      //   //   ),
      //   // ),
      // ),
    );
  }
}
