import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/models/im_user_status.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/business_logic/listener_model/ui_group_listener_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_conversation_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_friendship_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_self_info_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_setting_model.dart';
import 'package:im_uikit_plugin/data_services/core/im_uikit_config.dart';
import 'package:im_uikit_plugin/data_services/core/web_support/uikit_web_support.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/theme/ui_theme_view_model.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:tencent_chat_i18n_tool/tools/i18n_tool.dart';

import 'core_services.dart';

typedef EmptyAvatarBuilder = Widget Function(BuildContext context);

class LoginInfo {
  final String userID;
  final String userSig;
  final int appID;
  final ImUserFullInfo? loginUser;

  LoginInfo({
    this.appID = 0,
    this.userSig = "",
    this.userID = "",
    this.loginUser,
  });
}

class CoreServicesImpl implements CoreServices {
  ImUserFullInfo? _loginInfo;
  late int _appID;
  late String _userID;
  late String _userSig;
  ValueChanged<ImUikitCallback>? onCallback;
  VoidCallback? webLoginSuccess;
  bool isLoginSuccess = false;

  ImUserFullInfo? get loginUserInfo {
    return _loginInfo;
  }

  LoginInfo get loginInfo {
    return LoginInfo(
      appID: _appID,
      userID: _userID,
      userSig: _userSig,
      loginUser: _loginInfo,
    );
  }

  EmptyAvatarBuilder? _emptyAvatarBuilder;

  EmptyAvatarBuilder? get emptyAvatarBuilder {
    return _emptyAvatarBuilder;
  }

  setEmptyAvatarBuilder(EmptyAvatarBuilder builder) {
    _emptyAvatarBuilder = builder;
  }

  setGlobalConfig(ImUikitConfig? config) {
    final UiSelfInfoViewModel selfInfoViewModel =
        serviceLocator<UiSelfInfoViewModel>();
    final UiSettingModel settingModel = serviceLocator<UiSettingModel>();
    selfInfoViewModel.globalConfig = config;
    settingModel.init();
  }

  addIdentifier() {
    UikitWebSupport.addSetterToWindow();
    UikitWebSupport.addIdentifierToWindow();
  }

  @override
  Future<bool?> init({
    ValueChanged<ImUikitCallback>? onUikitCallbackListener,
    required int appID,
    required LogLevel logLevel,
    required ImSDKListener listener,
    Language? language,
    String? extraLanguage,
    ImUikitConfig? config,
    DeviceType? platform,
    String? uikitLogPath,
    VoidCallback? onWebLoginSuccess,
  }) async {
    if (platform != null) {
      UikitScreenUtils.deviceType = platform;
    }
    addIdentifier();
    if (extraLanguage != null) {
      Future.delayed(const Duration(milliseconds: 1), () {
        I18nUtils(null, extraLanguage);
      });
    } else if (language != null) {
      Future.delayed(const Duration(milliseconds: 1), () {
        I18nUtils(null, language.value);
      });
    }
    if (onUikitCallbackListener != null) {
      onCallback = onUikitCallbackListener;
    }
    setGlobalConfig(config);
    _appID = appID;
    webLoginSuccess = onWebLoginSuccess;
    final result = await ImSDKPlugin.imManager.initSDK(
      appID: appID.toString(),
      logLevel: logLevel,
      listener: ImSDKListener(
        onConnectFailed: listener.onConnectFailed,
        onConnectSuccess: () {
          if (PlatformUtils().isWeb) {
            didLoginSuccess();
            if (onWebLoginSuccess != null) {
              onWebLoginSuccess();
            }
          }
          listener.onConnectSuccess();
        },
        onConnecting: listener.onConnecting,
        onKickedOffline: listener.onKickedOffline,
        onUserStatusChanged: (List<ImUserStatus> userStatusList) {
          updateUserStatusList(userStatusList);
          listener.onUserStatusChanged(userStatusList);
        },
        onSelfInfoUpdated: (ImUserFullInfo info) {
          listener.onSelfInfoUpdated(info);
          serviceLocator<UiSelfInfoViewModel>().setLoginInfo(info);
          _loginInfo = info;
        },
        onUserSigExpired: listener.onUserSigExpired,
      ),
    );
    if (result.code == 0) {
      return true;
    } else {
      return false;
    }
  }

  @override
  Future<void> setDataFromNative({
    required String userId,
    ValueChanged<ImUikitCallback>? onImUikitCallbackListener,
    ImUikitConfig? config,
    Language? language,
    String? extraLanguage,
  }) async {
    _userID = userId;
    if (extraLanguage != null) {
      Future.delayed(const Duration(milliseconds: 1), () {
        I18nUtils(null, extraLanguage);
      });
    } else if (language != null) {
      Future.delayed(const Duration(milliseconds: 1), () {
        I18nUtils(null, language.value);
      });
    }
    if (onImUikitCallbackListener != null) {
      onCallback = onImUikitCallbackListener;
    }
    setGlobalConfig(config);
    if (!PlatformUtils().isWeb) {
      didLoginSuccess();
    }
  }

  void addInitListener() {
    final UiFriendshipViewModel uiFriendshipViewModel =
        serviceLocator<UiFriendshipViewModel>();
    final UiConversationViewModel uiConversationViewModel =
        serviceLocator<UiConversationViewModel>();
    final UiChatGlobalModel uiChatViewModel =
        serviceLocator<UiChatGlobalModel>();
    final UiGroupListenerModel uiGroupListenerModel =
        serviceLocator<UiGroupListenerModel>();

    uiFriendshipViewModel.setFriendListener();
    uiConversationViewModel.setConversationListener();
    uiChatViewModel.setAdvancedMsgListener();
    uiGroupListenerModel.setGroupListener();
  }

  void removeListener() {
    final UiFriendshipViewModel uiFriendshipViewModel =
        serviceLocator<UiFriendshipViewModel>();
    final UiConversationViewModel uiConversationViewModel =
        serviceLocator<UiConversationViewModel>();
    final UiChatGlobalModel tuiChatViewModel =
        serviceLocator<UiChatGlobalModel>();
    final UiGroupListenerModel tuiGroupListenerModel =
        serviceLocator<UiGroupListenerModel>();

    uiFriendshipViewModel.removeFriendshipListener();
    uiConversationViewModel.removeConversationListener();
    tuiChatViewModel.removeAdvanceMsgListener();
    tuiGroupListenerModel.removeGroupListener();
  }

  callOnCallback(ImUikitCallback callbackValue) {
    if (onCallback != null) {
      Future.delayed(const Duration(milliseconds: 500), () {
        onCallback!(callbackValue);
      });
    } else {
      Logger.info(
        "Uikit Callback: ${callbackValue.type} - ${callbackValue.stackTrace}",
      );
    }
  }

  initDataModel() {
    final UiFriendshipViewModel uiFriendshipViewModel =
        serviceLocator<UiFriendshipViewModel>();
    final UiConversationViewModel uiConversationViewModel =
        serviceLocator<UiConversationViewModel>();

    uiFriendshipViewModel.initFriendShipModel();
    uiConversationViewModel.initConversation();
  }

  clearData() {
    final UiFriendshipViewModel uiFriendshipViewModel =
        serviceLocator<UiFriendshipViewModel>();
    final UiConversationViewModel uiConversationViewModel =
        serviceLocator<UiConversationViewModel>();
    final UiChatGlobalModel tuiChatViewModel =
        serviceLocator<UiChatGlobalModel>();

    uiFriendshipViewModel.clearData();
    uiConversationViewModel.clearData();
    tuiChatViewModel.clearData();
  }

  updateUserStatusList(List<ImUserStatus> newUserStatusList) {
    try {
      final UiSelfInfoViewModel selfInfoViewModel =
          serviceLocator<UiSelfInfoViewModel>();
      if (selfInfoViewModel.globalConfig?.isShowOnlineStatus == false) {
        return;
      }

      final UiFriendshipViewModel uiFriendShipViewModel =
          serviceLocator<UiFriendshipViewModel>();
      final currentUserStatusList = uiFriendShipViewModel.userStatusList;

      for (int i = 0; i < newUserStatusList.length; i++) {
        final int indexInCurrentUserList = currentUserStatusList.indexWhere(
          (element) => element.userID == newUserStatusList[i].userID,
        );
        if (indexInCurrentUserList == -1) {
          currentUserStatusList.add(newUserStatusList[i]);
        } else {
          currentUserStatusList[indexInCurrentUserList] = newUserStatusList[i];
        }
      }

      uiFriendShipViewModel.userStatusList = currentUserStatusList;
    } catch (e) {}
  }

  @override
  Future login({required String userID, required String userSig}) async {
    _userID = userID;
    _userSig = userSig;
    ImValueCallback result = await ImSDKPlugin.imManager.login(
      userID: userID,
      userSig: userSig,
    );
    if (!PlatformUtils().isWeb) {
      didLoginSuccess();
    }
    if (result.code != 0) {
      callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorCode: result.code,
          errorMsg: result.msg,
        ),
      );
    }
    return result;
  }

  void didLoginSuccess() async {
    if (isLoginSuccess == true) {
      return;
    }
    isLoginSuccess = true;
    addInitListener();
    initDataModel();

    if (CommonUtils.checkString(_userID) == null) {
      ImValueCallback<String> getLoginUserRes = await ImSDKPlugin.imManager
          .getLoginUser();
      if (getLoginUserRes.code == 0) {
        _userID = getLoginUserRes.data ?? "";
      }
    }

    getUsersInfoWithRetry();
  }

  void getUsersInfoWithRetry() async {
    ImValueCallback<List<ImUserFullInfo>>? res;
    bool success = false;

    while (!success) {
      res = await getUsersInfo(userIDList: [_userID]);
      if (res.code == 0 &&
          res.data != null &&
          res.data!.isNotEmpty &&
          res.data!.firstWhereOrNull((element) => element.userId == _userID) !=
              null) {
        success = true;
      } else {
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    _loginInfo = res?.data!.firstWhereOrNull(
      (element) => element.userId == _userID,
    );
    final UiSelfInfoViewModel selfInfoViewModel =
        serviceLocator<UiSelfInfoViewModel>();
    if (_loginInfo != null) {
      selfInfoViewModel.setLoginInfo(_loginInfo);
    }
  }

  // Deprecated
  void didLoginOut() {
    removeListener();
    clearData();
    _loginInfo = null;
    serviceLocator<UiSelfInfoViewModel>().setLoginInfo(_loginInfo);
  }

  @override
  Future<ImCallback> logout() async {
    final result = await ImSDKPlugin.imManager.logout();
    isLoginSuccess = false;
    removeListener();
    clearData();
    serviceLocator<UiSelfInfoViewModel>().setLoginInfo(null);
    return result;
  }

  @override
  Future<ImCallback> logoutWithoutClearData() async {
    final result = await ImSDKPlugin.imManager.logout();
    isLoginSuccess = false;
    removeListener();
    serviceLocator<UiSelfInfoViewModel>().setLoginInfo(null);
    return result;
  }

  @override
  Future unInit() async {
    final result = await ImSDKPlugin.imManager.unInitSDK();
    return result;
  }

  @override
  Future<ImValueCallback<List<ImUserFullInfo>>> getUsersInfo({
    required List<String> userIDList,
  }) {
    return ImSDKPlugin.imManager.getUsersInfo(userIDList: userIDList);
  }

  @override
  Future<ImCallback> setOfflinePushConfig({
    required String token,
    bool isTPNSToken = false,
    int? businessID,
  }) {
    return ImSDKPlugin.imManager.getOfflinePushManager().setOfflinePushConfig(
      businessID: businessID?.toDouble() ?? 0,
      token: token,
      isTPNSToken: isTPNSToken,
    );
  }

  @override
  Future<ImCallback> setSelfInfo({required ImUserFullInfo userFullInfo}) {
    return ImSDKPlugin.imManager.setSelfInfo(userFullInfo: userFullInfo);
  }

  @override
  setTheme({required UiTheme theme}) {
    // 合并传入Theme和默认Theme
    final UiThemeViewModel _theme = serviceLocator<UiThemeViewModel>();
    Map<String, Color?> jsonMap = Map.from(CommonColor.defaultTheme.toJson());
    Map<String, Color?> jsonInputThemeMap = Map.from(theme.toJson());

    jsonInputThemeMap.forEach((key, value) {
      if (value != null) {
        jsonMap.update(key, (v) => value);
      }
    });
    _theme.theme = UiTheme.fromJson(jsonMap);
  }

  @override
  setDarkTheme() {
    final UiThemeViewModel _theme = serviceLocator<UiThemeViewModel>();
    _theme.theme = UiTheme.dark; //Dark
  }

  @override
  setLightTheme() {
    final UiThemeViewModel _theme = serviceLocator<UiThemeViewModel>();
    _theme.theme = UiTheme.light; //Light
  }

  @override
  Future<ImCallback> setOfflinePushStatus({
    required AppStatus status,
    int? totalCount,
  }) {
    if (status == AppStatus.foreground) {
      return ImSDKPlugin.imManager.getOfflinePushManager().doForeground();
    } else {
      return ImSDKPlugin.imManager.getOfflinePushManager().doBackground(
        unreadCount: totalCount ?? 0,
      );
    }
  }

  @override
  setDeviceType(DeviceType deviceType) {
    UikitScreenUtils.deviceType = deviceType;
  }
}
