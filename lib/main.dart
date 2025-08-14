import 'dart:io';

import 'package:ak_nc/db/db.dart';
import 'package:ak_nc/screens/history_screen.dart';
import 'package:ak_nc/screens/update_screen.dart';
import 'package:ak_nc/theme/app_colors.dart';
import 'package:ak_nc/theme/app_theme_extension.dart';
import 'package:ak_nc/utils/helperClass/Debouncer.dart';
import 'package:ak_nc/utils/helperClass/PersistentLogger.dart';
import 'package:ak_nc/utils/helperClass/SvgStrokePainter.dart';
import 'package:ak_nc/utils/helperFn/checkForUpdate.dart';
import 'package:ak_nc/utils/helperFn/isInternetAvailable.dart';
import 'package:ak_nc/utils/helperFn/requestNotificationPermission.dart';
import 'package:ak_nc/utils/helperFn/showInitialDisclaimer.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import "screens/explore_screen.dart";
import 'screens/home_screen.dart';
import 'screens/setting_screen.dart';
import 'theme/themes.dart';
// import 'dart:ui' as ui;

final ValueNotifier<int> bottomNavigationCurrentIndex = ValueNotifier(0);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  const AndroidInitializationSettings androidInitSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initSettings = InitializationSettings(
    android: androidInitSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(initSettings);
}

final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

void main() {
  requestNotificationPermission();
  initNotifications();

  runApp(
    MaterialApp(
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DatabaseProvider.closeAll(); // ✅ Close database on app exit
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      DatabaseProvider.closeAll(); // ✅ Handle background/kill events
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: BottomTabNavigation(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class BottomTabNavigation extends StatefulWidget {
  const BottomTabNavigation({super.key});

  @override
  State<BottomTabNavigation> createState() => _BottomTabNavigationState();
}

class _BottomTabNavigationState extends State<BottomTabNavigation> {
  int _currentIndex = 0;
  bool isNet = false;
  final homeBtnClickCountOnFocus = ValueNotifier<int>(0);
  final debouncer = Debouncer(delay: Duration(milliseconds: 500));

  late final List<Widget> _screens;

  List<Function()> unSubFnList = [];

  void checkIfFirstInit() async {
    SharedPreferences pref = await SharedPreferences.getInstance();

    bool? isFirstInit = pref.getBool("IS_FIRST_INIT");

    if ((isFirstInit == null || isFirstInit == true) && mounted) {
      if (await showInitialDisclaimer(context) == false) {
        // SystemNavigator.pop();
        await DatabaseProvider.closeAll();
        exit(0);
      } else {
        pref.setBool("IS_FIRST_INIT", false);
      }
    }
  }

  Future<void> setNetVal() async {
    bool online = await isInternetAvailable();
    setState(() {
      isNet = online;
    });
    print('Internet Status: $online');
  }

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(homeBtnClickCountOnFocus: homeBtnClickCountOnFocus),
      const UpdateScreen(),
      const HistoryScreen(),
      ExploreScreen(),
      SettingScreen(),
    ];
    // try {
    //   PersistentLogger().init(debugMode: kDebugMode);
    // } catch (e) {
    //   print(e);
    // }

    setNetVal().then((val) {
      final l = Connectivity().onConnectivityChanged.listen((status) async {
        debouncer.run((val) async {
          setNetVal();
          print('Internet Status: ($status)');
        }, null);
      });
      unSubFnList.add(l.cancel);
    });

    try {
      checkIfFirstInit();
    } catch (e) {
      print(e);
    }
    try {
      checkForUpdate(ctx: context, showAdditionalBtnOnDownloadPopUp: true);
    } catch (e) {
      print(e);
    }
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index && index == 0) {
      homeBtnClickCountOnFocus.value++;
    }
    bottomNavigationCurrentIndex.value = index;
    setState(() => _currentIndex = index);
  }

  @override
  void dispose() {
    for (var unSubFn in unSubFnList) {
      unSubFn();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppThemeExtension>()!.colors;

    return Scaffold(
      backgroundColor: appColors.bg,
      appBar: isNet
          ? null
          : AppBar(
              title: Text(
                "⚠️ No internet! 🚫🌐",
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.red,
            ),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        selectedItemColor: appColors.primary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.refresh), label: 'Update'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// class BottomTabNavigation extends StatefulWidget {
//   @override
//   _BottomTabNavigationState createState() => _BottomTabNavigationState();
// }

// class _BottomTabNavigationState extends State<BottomTabNavigation> {
//   int _currentIndex = 0;
//   final ValueNotifier<int> homeBtnClickCountOnFocus = ValueNotifier(0);

//   @override
//   Widget build(BuildContext context) {
//     AppColors appColors = Theme.of(
//       context,
//     ).extension<AppThemeExtension>()!.colors;

//     final List<Widget> screens = [
//       HomeScreen(homeBtnClickCountOnFocus: homeBtnClickCountOnFocus),
//       UpdateScreen(),
//       HistoryScreen(),
//       ExploreScreen(),
//       SettingScreen(),
//     ];
//     return Scaffold(
//       // body: _screens[_currentIndex],
//       backgroundColor: appColors.bg,
//       body: IndexedStack(index: _currentIndex, children: screens),
//       bottomNavigationBar: BottomNavigationBar(
//         // backgroundColor: appColors.bg,
//         type: BottomNavigationBarType.fixed,
//         // selectedItemColor: appColors.txt,
//         // unselectedItemColor: appColors.cardTxt,
//         currentIndex: _currentIndex,
//         onTap: (index) {
//           setState(() => _currentIndex = index);
//           if (_currentIndex == index) {
//             if (index == 0) {
//               homeBtnClickCountOnFocus.value =
//                   homeBtnClickCountOnFocus.value + 1;
//             }
//           }
//         },
//         items: [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
//           BottomNavigationBarItem(icon: Icon(Icons.refresh), label: 'Update'),
//           BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
//           BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.settings),
//             label: 'Settings',
//           ),
//         ],
//       ),
//     );
//   }
// }

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..forward();

    animation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 300), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MyApp()),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return CustomPaint(
              size: const Size(200, 200),
              painter: SvgStrokePainter(animation.value),
            );
          },
        ),
      ),
    );
  }
}

// class SplashScreen extends StatefulWidget {
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;

//   @override
//   void initState() {
//     super.initState();

//     _controller = AnimationController(
//       vsync: this,
//       duration: Duration(seconds: 4),
//     );

//     _controller.forward();

//     _controller.addStatusListener((status) {
//       if (status == AnimationStatus.completed) {
//         // Navigate to next screen after animation completes
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const MyApp()), // replace with your main widget
//         );
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Center(
//         child: CustomPaint(
//           painter: TextDrawPainter(_controller),
//           size: Size(double.infinity, 200),
//         ),
//       ),
//     );
//   }
// }

// class TextDrawPainter extends CustomPainter {
//   final Animation<double> animation;

//   TextDrawPainter(this.animation) : super(repaint: animation);

//   @override
//   void paint(Canvas canvas, Size size) {
//     final text = 'Welcome!';
//     final textStyle = TextStyle(
//       fontSize: 60,
//       fontWeight: FontWeight.bold,
//       foreground: Paint()
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = 2
//         ..color = Colors.white,
//     );

//     final textPainter = TextPainter(
//       text: TextSpan(text: text, style: textStyle),
//       textDirection: TextDirection.ltr,
//     )..layout();

//     final offset = Offset(
//       (size.width - textPainter.width) / 2,
//       (size.height - textPainter.height) / 2,
//     );

//     final path = Path();
//     textPainter.paint(canvas, offset);
//     textPainter.getBoxesForSelection(
//       TextSelection(baseOffset: 0, extentOffset: text.length),
//     );

//     final paragraphBuilder = ui.ParagraphBuilder(
//       ui.ParagraphStyle(fontSize: 60, fontWeight: FontWeight.bold),
//     )..pushStyle(ui.TextStyle(
//         foreground: Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 2
//           ..color = Colors.white,
//       ))
//       ..addText(text);

//     final paragraph = paragraphBuilder.build()
//       ..layout(ui.ParagraphConstraints(width: size.width));

//     final textPath = paragraph.getBoxesForRange(0, text.length).fold<Path>(
//       Path(),
//       (path, box) => path
//         ..addRect(Rect.fromLTWH(
//           box.left + (size.width - paragraph.maxIntrinsicWidth) / 2,
//           box.top + (size.height - paragraph.height) / 2,
//           box.right - box.left,
//           box.bottom - box.top,
//         )),
//     );

//     final pathMetrics = textPath.computeMetrics();
//     final drawPath = Path();

//     for (final metric in pathMetrics) {
//       drawPath.addPath(metric.extractPath(0, metric.length * animation.value), Offset.zero);
//     }

//     final paint = Paint()
//       ..color = Colors.white
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2;

//     canvas.drawPath(drawPath, paint);
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// }
