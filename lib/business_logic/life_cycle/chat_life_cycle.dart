import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/base_life_cycle.dart';

class ChatLifeCycle {
  /// 新消息上屏前拦截
  /// 如果返回 null，则不会渲染此消息
  MessageInterceptor newMessageWillMount;

  /// 修改后的消息上屏前拦截
  MessageInterceptor modifiedMessageWillMount;

  /// 消息发送后回调
  MessageSendCallback messageDidSend;

  /// 获取历史消息列表后，渲染前拦截
  /// 你可以在这里添加或删除部分消息
  MessageListInterceptor didGetHistoricalMessageList;

  /// 删除消息前拦截
  /// 返回 `true` 继续删除，返回 `false` 阻止删除
  /// 你可以在这里弹出二次确认框
  FutureBool Function(String msgID) shouldDeleteMessage;

  /// 清空历史消息前拦截
  /// 返回 `true` 继续清空，返回 `false` 阻止清空
  /// 你可以在这里弹出二次确认框
  FutureBool Function(String conversationID) shouldClearHistoricalMessageList;

  /// 消息渲染前拦截
  bool Function(ImMessage msg) messageShouldMount;

  /// 消息列表渲染前拦截
  /// 你可以在这里添加或删除部分消息
  MessageListSyncInterceptor messageListWillMount;

  ChatLifeCycle({
    this.shouldClearHistoricalMessageList =
        DefaultLifeCycle.defaultAsyncBooleanHandler,
    this.shouldDeleteMessage = DefaultLifeCycle.defaultAsyncBooleanHandler,
    this.messageDidSend = DefaultLifeCycle.defaultNullCallbackHandler,
    this.didGetHistoricalMessageList =
        DefaultLifeCycle.defaultMessageListHandler,
    this.modifiedMessageWillMount = DefaultLifeCycle.defaultMessageHandler,
    this.newMessageWillMount = DefaultLifeCycle.defaultMessageHandler,
    this.messageShouldMount = DefaultLifeCycle.defaultBooleanHandler,
    this.messageListWillMount = DefaultLifeCycle.defaultMessageListSyncHandler,
  });
}
