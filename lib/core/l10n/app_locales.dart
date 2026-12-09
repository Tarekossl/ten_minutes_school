import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppLocales {
  static const english = Locale('en');
  static const bangla = Locale('bn');
  static const supported = [english, bangla];
  static const path = 'assets/translations';

  /// The localization delegates for `MaterialApp`.
  ///
  /// easy_localization's `context.localizationDelegates` adds the old
  /// `package:flutter/material` delegates. Widgets from `material_ui` look up
  /// a different `MaterialLocalizations` type, so in Bangla they would find
  /// none and throw. Only easy_localization's own translation delegate (the
  /// first entry) is kept, followed by material_ui's delegates, which include
  /// Material, Cupertino and Widgets.
  static List<LocalizationsDelegate<dynamic>> delegates(BuildContext context) =>
      [
        context.localizationDelegates.first,
        ...GlobalMaterialLocalizations.delegates,
      ];
}
