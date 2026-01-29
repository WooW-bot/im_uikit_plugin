import 'package:flutter/foundation.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_sdk_listener.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/data_services/core/im_uikit_config.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';

enum AppStatus { foreground, background }

enum Language {
  /// Chinese, Traditional
  zhHant("zh-Hant"),

  /// Chinese, Simplified
  zhHans("zh-Hans"),

  /// English
  en("en"),

  /// Korean
  ko("ko"),

  /// Japanese
  ja("ja");

  final String value;

  const Language(this.value);
}

abstract class CoreServices {
  Future<bool?> init({
    required int appID,
    required LogLevel logLevel,
    required ImSDKListener listener,
    ValueChanged<ImUikitCallback>? onUikitCallbackListener,
    ImUikitConfig? config,
    Language? language,
  });

  Future<void> setDataFromNative({
    required String userId,

    /// Callback from TUIKit invoke, includes IM SDK API error, notify information, Flutter error.
    ValueChanged<ImUikitCallback>? onImUikitCallbackListener,
    ImUikitConfig? config,

    /// only support "en" and "zh" temporally
    Language? language,
    String? extraLanguage,
  });

  Future login({required String userID, required String userSig});

  Future logout();

  Future logoutWithoutClearData();

  Future unInit();

  Future<ImValueCallback<List<ImUserFullInfo>>> getUsersInfo({
    required List<String> userIDList,
  });

  // 注意：uikit的离线推送不支持TPNS
  // Note: uikit's offline push do not supports TPNS
  Future<ImCallback> setOfflinePushConfig({
    bool isTPNSToken = false,
    int businessID,
    required String token,
  });

  Future<ImCallback> setSelfInfo({required ImUserFullInfo userFullInfo});

  Future<ImCallback> setOfflinePushStatus({
    required AppStatus status,
    int? totalCount,
  });

  setTheme({required UiTheme theme});

  setDarkTheme();

  setLightTheme();

  setDeviceType(DeviceType deviceType);
}
