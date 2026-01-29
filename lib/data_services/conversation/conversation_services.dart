import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_conversation_listener.dart';

abstract class ConversationService {
  Future<ImConversationResult?> getConversationList({
    required String nextSeq,
    required int count,
  });

  Future<ImConversation?> getConversation({required String conversationID});

  Future<ImCallback> pinConversation({
    required String conversationID,
    required bool isPinned,
  });

  Future<ImCallback> deleteConversation({required String conversationID});

  Future<void> setConversationListener(ImConversationListener? listener);

  Future<ImCallback> setConversationDraft({
    required String conversationID,
    String? draftText,
  });

  Future<int> getTotalUnreadCount();

  Future<ImConversation?> getConversationListByConversationId({
    required String convID,
  });
}
