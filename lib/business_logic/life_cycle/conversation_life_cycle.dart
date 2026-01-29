import 'package:im_uikit_plugin/business_logic/life_cycle/base_life_cycle.dart';

class ConversationLifeCycle {
  /// 删除会话前拦截
  /// 返回 `true` 继续删除，返回 `false` 阻止删除
  /// 你可以在这里弹出二次确认框
  FutureBool Function(String conversationID) shouldDeleteConversation;

  /// 清空指定会话历史消息前拦截
  /// 返回 `true` 继续清空，返回 `false` 阻止清空
  /// 你可以在这里弹出二次确认框
  FutureBool Function(String conversationID)
  shouldClearHistoricalMessageForConversation;

  /// 会话列表渲染或更新前拦截
  ConversationListInterceptor conversationListWillMount;

  ConversationLifeCycle({
    this.conversationListWillMount =
        DefaultLifeCycle.defaultConversationListHandler,
    this.shouldClearHistoricalMessageForConversation =
        DefaultLifeCycle.defaultAsyncBooleanHandler,
    this.shouldDeleteConversation =
        DefaultLifeCycle.defaultAsyncBooleanHandler,
  });
}
