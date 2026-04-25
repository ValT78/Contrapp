import 'package:contrapp/main_helpers/contract_state.dart';
import 'package:contrapp/main_helpers/contract_storage.dart';
import 'package:contrapp/main_helpers/save_before_action_dialog.dart';
import 'package:contrapp/object/equip_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_window_close/flutter_window_close.dart';
import 'package:provider/provider.dart';

import 'pages/attach_page.dart';
import 'pages/calendar_page.dart';
import 'pages/common_page.dart';
import 'pages/complement_page.dart';
import 'pages/equip_page.dart';
import 'pages/home_page.dart';
import 'pages/recap_page.dart';

export 'package:contrapp/main_helpers/contract_address_helpers.dart';
export 'package:contrapp/main_helpers/contract_duration_helpers.dart';
export 'package:contrapp/main_helpers/contract_signer_helpers.dart';
export 'package:contrapp/main_helpers/contract_state.dart';
export 'package:contrapp/main_helpers/contract_storage.dart';
export 'package:contrapp/main_helpers/contract_totals.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<bool> showExitDialog(BuildContext context) async {
  return showSaveBeforeActionDialog(
    context,
    title: 'Voulez vous quitter ?',
    saveLabel: 'Sauvegarder et Quitter',
    destructiveLabel: 'Quitter',
  );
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
        '/complement': (context) => const ComplementPage(),
        '/recap': (context) => const RecapPage(),
      },
    );
  }
}
