import 'package:material_ui/material_ui.dart';

abstract final class AppLocales {
  static const english = Locale('en');
  static const bangla = Locale('bn');
  static const supported = [english, bangla];
  static const path = 'assets/translations';
}
