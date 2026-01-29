import 'package:flutter/cupertino.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/data_services/core/im_uikit_config.dart';

class UiSelfInfoViewModel extends ChangeNotifier {
  ImUserFullInfo? _loginInfo;
  ImUikitConfig? _globalConfig;

  ImUikitConfig? get globalConfig => _globalConfig;

  set globalConfig(ImUikitConfig? value) {
    _globalConfig = value;
    notifyListeners();
  }

  ImUserFullInfo? get loginInfo {
    return _loginInfo;
  }

  setLoginInfo(ImUserFullInfo? value) {
    _loginInfo = value;
    notifyListeners();
  }
}
