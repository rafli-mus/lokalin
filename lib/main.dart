import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'data/store.dart';
import 'nav.dart';
import 'screens/explore.dart';
import 'screens/home.dart';
import 'screens/mine.dart';
import 'screens/saved.dart';
import 'screens/splash.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id');
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  await store.load();
  runApp(const LokalinApp());
}

class LokalinApp extends StatelessWidget {
  const LokalinApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Lokalin',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('id'),
        supportedLocales: const [Locale('id'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const SplashScreen(next: Shell()),
      );
}

class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: Nav.tab,
        builder: (context, i, _) => PopScope(
          canPop: i == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) Nav.tab.value = 0;
          },
          child: Scaffold(
            body: IndexedStack(index: i, children: const [HomeScreen(), ExploreScreen(), SavedScreen(), MineScreen()]),
            bottomNavigationBar: DecoratedBox(
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
              child: ListenableBuilder(
                listenable: store,
                builder: (context, _) => NavigationBar(
                  selectedIndex: i,
                  onDestinationSelected: (v) => Nav.tab.value = v,
                  destinations: [
                    const NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront_rounded), label: 'Beranda'),
                    const NavigationDestination(icon: Icon(Icons.search_rounded), selectedIcon: Icon(Icons.manage_search_rounded), label: 'Jelajahi'),
                    NavigationDestination(
                      icon: Badge(
                        isLabelVisible: store.favorites.isNotEmpty,
                        label: Text('${store.favorites.length}'),
                        backgroundColor: AppColors.primary,
                        child: const Icon(Icons.favorite_border_rounded),
                      ),
                      selectedIcon: const Icon(Icons.favorite_rounded),
                      label: 'Disimpan',
                    ),
                    const NavigationDestination(icon: Icon(Icons.badge_outlined), selectedIcon: Icon(Icons.badge_rounded), label: 'Usahaku'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
