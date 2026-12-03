import 'package:material_ui/material_ui.dart';

/// Navigasi antar tab (dipakai juga oleh beranda untuk membuka Jelajahi dengan filter).
class Nav {
  static final tab = ValueNotifier<int>(0);
  static final exploreCategory = ValueNotifier<Object?>(null);
  static final exploreFocus = ValueNotifier<int>(0);

  static void explore({Object? category, bool focus = false}) {
    exploreCategory.value = category;
    if (focus) exploreFocus.value++;
    tab.value = 1;
  }
}

