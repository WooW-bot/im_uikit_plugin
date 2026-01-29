import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_class.dart';

/// 消息拦截器：接收一个消息对象，返回处理后的消息对象（或 null）
typedef MessageInterceptor = Future<ImMessage?> Function(ImMessage message);

/// 消息发送回调：接收消息发送结果的回调
typedef MessageSendCallback = Function(ImValueCallback<ImMessage> res);

/// 消息列表拦截器：接收消息列表，返回处理后的消息列表
typedef MessageListInterceptor =
    Future<List<ImMessage>> Function(List<ImMessage> messageList);

/// 同步消息列表拦截器：接收消息列表，同步返回处理后的消息列表
typedef MessageListSyncInterceptor =
    List<ImMessage> Function(List<ImMessage> messageList);

/// 异步布尔回调：返回 Future<bool>
typedef FutureBool = Future<bool>;

/// 添加好友回调
typedef AddFriendCallback =
    Function(
      String userID,
      String? remark,
      String? friendGroup,
      String? addWording,
    );

/// 会话列表拦截器
typedef ConversationListInterceptor =
    Future<List<ImConversation?>> Function(
      List<ImConversation?> conversationList,
    );

/// 好友列表拦截器
typedef FriendListInterceptor =
    Future<List<ImFriendInfo>> Function(List<ImFriendInfo> friendList);

/// 好友信息拦截器
typedef FriendInfoInterceptor =
    Future<ImFriendInfo?> Function(ImFriendInfo? friendInfo);

/// TUIKit 所有生命周期钩子的默认实现
abstract class DefaultLifeCycle {
  /// 默认会话列表处理：直接返回原列表
  static Future<List<ImConversation?>> defaultConversationListHandler(
    List<ImConversation?> list,
  ) async {
    return list;
  }

  /// 默认好友列表处理：直接返回原列表
  static Future<List<ImFriendInfo>> defaultFriendListHandler(
    List<ImFriendInfo> list,
  ) async {
    return list;
  }

  /// 默认消息处理：直接返回原消息
  static Future<ImMessage> defaultMessageHandler(ImMessage message) async {
    return message;
  }

  /// 默认双消息处理：直接返回原消息
  static Future<ImMessage> defaultTwoMessagesHandler(
    ImMessage message, [
    ImMessage? repliedMessage,
  ]) async {
    return message;
  }

  /// 默认消息列表处理：直接返回原列表
  static Future<List<ImMessage>> defaultMessageListHandler(
    List<ImMessage> list,
  ) async {
    return list;
  }

  /// 默认同步消息列表处理：直接返回原列表
  static List<ImMessage> defaultMessageListSyncHandler(List<ImMessage> list) {
    return list;
  }

  /// 默认异步布尔处理：返回 true
  static Future<bool> defaultAsyncBooleanHandler(dynamic) async {
    return true;
  }

  /// 默认布尔处理：返回 true
  static bool defaultBooleanHandler(dynamic) {
    return true;
  }

  /// 默认空回调处理
  static defaultNullCallbackHandler(dynamic) {}

  /// 默认添加好友处理：返回 true
  static Future<bool> defaultAddFriendHandler(
    String userID,
    String? remark,
    String? friendGroup,
    String? addWording, [
    BuildContext? context,
  ]) async {
    return true;
  }

  /// 默认添加群组处理：返回 true
  static Future<bool> defaultAddGroupHandler(
    String groupID,
    String message, [
    BuildContext? context,
  ]) async {
    return true;
  }

  /// 默认好友信息处理：直接返回原好友信息
  static Future<ImFriendInfo?> defaultFriendInfoHandler(
    ImFriendInfo? friendInfo,
  ) async {
    return friendInfo;
  }

  /// 默认退群提醒：弹出提示
  static Future<void> defaultLeaveGroupHandler() async {
    // 这种情况下，你必须实现确切的生命周期钩子。
    ImUikitClass.onImCallback(
      ImUikitCallback(
        type: CallbackType.info,
        infoRecommendText: "请传入离开群组生命周期函数，提供返回首页或其他页面的导航方法。",
        infoCode: 6661402,
      ),
    );
    return;
  }
}
