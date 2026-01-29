import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_conversation_view_model.dart';

class ImUikitConversationController {
  late UiConversationViewModel model;

  /// Get the selected conversation currently
  ImConversation? get selectedConversation {
    return model.selectedConversation;
  }

  /// Set the selected conversation currently
  set selectedConversation(ImConversation? conversation) {
    model.selectedConversation = conversation;
  }

  /// Get the conversation list
  List<ImConversation?> get conversationList {
    return model.conversationList;
  }

  /// Set the conversation list
  set conversationList(List<ImConversation?> conversationList) {
    model.conversationList = conversationList;
  }

  /// Load the conversation list to UI
  loadData({int count = 40}) {
    model.loadData(count: count);
  }

  /// Reload the conversation list to UI
  reloadData({int count = 100}) {
    model.refresh(count: count);
  }

  /// Pin one conversation to the top
  Future<ImCallback> pinConversation({
    required String conversationID,
    required bool isPinned,
  }) {
    return model.pinConversation(
      conversationID: conversationID,
      isPinned: isPinned,
    );
  }

  /// Set the draft for a conversation
  Future<ImCallback> setConversationDraft({
    required String conversationID,
    String? draftText,
  }) {
    return model.setConversationDraft(
      conversationID: conversationID,
      draftText: draftText,
    );
  }

  /// Clear the historical message in a specific conversation
  Future<ImCallback?>? clearHistoryMessage({
    required ImConversation conversation,
  }) {
    final convType = conversation.type;
    final convID = convType == 1 ? conversation.userID : conversation.groupID;
    if (convType != null && convID != null) {
      return model.clearHistoryMessage(convID: convID, convType: convType);
    }
    return null;
  }

  /// Delete a conversation
  Future<ImCallback?> deleteConversation({required String conversationID}) {
    return model.deleteConversation(conversationID: conversationID);
  }

  /// Clear the conversation list from UI
  dispose() {
    model.clearData();
  }

  /// Scroll to a specific conversation, this conversation must be existed in conversation list.
  /// If not exist, invoking `loadData` recursively, until find the target conversation.
  scrollToConversation(String conversationID) {
    model.scrollToConversation = conversationID;
  }
}
