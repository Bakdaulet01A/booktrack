import 'package:flutter/foundation.dart';

/// The selected bottom-navigation tab, so a screen can send the user to
/// another tab (for example the empty library to Explore).
class HomeTabs extends ValueNotifier<int> {
  HomeTabs() : super(0);

  static const explore = 0;
  static const library = 1;
  static const statistics = 2;
  static const profile = 3;

  void select(int tab) => value = tab;
}
