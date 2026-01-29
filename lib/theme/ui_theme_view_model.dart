import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';

import 'color.dart';

class UiThemeViewModel extends ChangeNotifier {
  UiTheme _theme = CommonColor.defaultTheme;

  UiTheme get theme {
    return _theme;
  }

  set theme(UiTheme theme) {
    _theme = theme;
    notifyListeners();
  }
}
