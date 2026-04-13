import 'package:contrapp/main_helpers/contract_state.dart';
import 'package:contrapp/main_helpers/contract_storage.dart';
import 'package:contrapp/object/equip_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_window_close/flutter_window_close.dart';
import 'package:provider/provider.dart';

import 'pages/attach_page.dart';
import 'pages/calendar_page.dart';
import 'pages/common_page.dart';
import 'pages/equip_page.dart';
import 'pages/home_page.dart';
import 'pages/recap_page.dart';

export 'package:contrapp/main_helpers/contract_address_helpers.dart';
export 'package:contrapp/main_helpers/contract_state.dart';
export 'package:contrapp/main_helpers/contract_storage.dart';
export 'package:contrapp/main_helpers/contract_totals.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<bool> showExitDialog(BuildContext context) async {
  final widthScreen = MediaQuery.of(context).size.width;
  return await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            child: Container(
              width: MediaQuery.of(context).size.width / 2,
              height: MediaQuery.of(context).size.height / 2,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 14),
                  Text(
                    'Voulez vous quitter ?',
                    style: TextStyle(
                      fontSize: 60 * widthScreen / 1920,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                      minimumSize: Size(1500, 100 * widthScreen / 1920),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                    child: Text(
                      'Annuler',
                      style: TextStyle(
                        fontSize: 60 * widthScreen / 1920,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: Size(1500, 100 * widthScreen / 1920),
                    ),
                    onPressed: () async {
                      await saveContract();
                      if (!context.mounted) { //
                        return;
                      }
                      Navigator.of(context).pop(true);
                    },
                    child: Text(
                      'Sauvegarder et Quitter',
                      style: TextStyle(
                        fontSize: 60 * widthScreen / 1920,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: Size(1500, 100 * widthScreen / 1920),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(true);
                    },
                    child: Text(
                      'Quitter',
                      style: TextStyle(
                        fontSize: 60 * widthScreen / 1920,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ) ??
      false;
}

void main() async {
  await loadAppData();
  runApp(
    ChangeNotifierProvider<EquipList>.value(
      value: equipPicked,
      child: const MyApp(),
    ),
  );
  FlutterWindowClose.setWindowShouldCloseHandler(() async {
    final shouldClose = await showExitDialog(navigatorKey.currentContext!);
    return shouldClose;
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      theme: ThemeData(
        fontFamily: 'Gotham',
      ),
      navigatorObservers: [routeObserver],
      initialRoute: '/home',
      routes: {
        '/home': (context) => const HomePage(),
        '/common': (context) => const CommonPage(),
        '/equip': (context) => const EquipPage(),
        '/calendar': (context) => const CalendarPage(),
        '/attach': (context) => const AttachPage(),
        '/recap': (context) => const RecapPage(),
      },
    );
  }
}
