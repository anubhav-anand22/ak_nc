import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/screens/logs_screen.dart';
import 'package:ak_nc/theme/app_colors.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
import 'package:ak_nc/utils/helperFn/exportData.dart';
import 'package:ak_nc/utils/helperFn/importData.dart';
import 'package:ak_nc/utils/helperFn/showConfirmationDialog.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class SettingScreen extends StatefulWidget {
  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  // final logger = PersistentLogger();
  PersistentLogger? logger;

  Future<void> clearCache(BuildContext context) async {
    bool? result = await showConfirmationDialog(context: context);
    if (result == true) {
      await DatabaseProvider.tmpDatabase.clearDb();
      await DatabaseProvider.appDatabase.clearCache();
      final tempDir = await getTemporaryDirectory();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
        logger?.info("✅ Cache cleared.");
      }
    }
  }

  @override
  @override
  void initState() {
    PersistentLogger.create(debugMode: true).then((l) {
      logger = l;
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;
    return Scaffold(
      appBar: AppBar(title: Text('Setting')),
      body: Center(
        child: Column(
          children: [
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
                  await DatabaseProvider.tmpDatabase.clearDb();
                }
              },
              isDanger: true,
            ),
            // Text('This is the Setting Screen'),
            // GestureDetector(
            //   onTap: () {
            //     exportData();
            //   },
            //   child: Padding(
            //     padding: const EdgeInsets.all(8.0),
            //     child: Text('Export'),
            //   ),
            // ),
            // SizedBox(height: 100),
            // GestureDetector(
            //   onTap: () {
            //     importData();
            //   },
            //   child: Padding(
            //     padding: const EdgeInsets.all(8.0),
            //     child: Text('Import'),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

class SettingBtnTile extends StatelessWidget {
  final String txt;
  final AppColors appColors;
  final String? btnTxt;
  final IconData? iconData;
  final Function()? onClick;
  final Function()? onDoubleClick;
  final Function()? onLongPress;
  final bool? isDanger;
  const SettingBtnTile({
    super.key,
    required this.txt,
    required this.appColors,
    this.btnTxt,
    this.iconData,
    this.onClick,
    this.onDoubleClick,
    this.onLongPress,
    this.isDanger,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(txt),
      trailing: GestureDetector(
        onTap: onClick,
        onDoubleTap: onDoubleClick,
        onLongPress: onLongPress,
        child: Container(
          padding: EdgeInsets.all(8),
          width: 50,
          decoration: BoxDecoration(
            color: isDanger == true
                ? appColors.danger
                : appColors.primary, // background color
            borderRadius: BorderRadius.circular(8), // rounded corners
          ),
          child: btnTxt == null
              ? iconData == null
                    ? null
                    : Icon(iconData, color: appColors.primaryTxt)
              : Text("", style: TextStyle(color: appColors.primaryTxt)),
        ),
      ),
    );
  }
}
