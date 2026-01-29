import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_conversation_listener.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/data_services/conversation/conversation_services.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';

class ConversationServicesImpl extends ConversationService {
  final CoreServicesImpl _coreService = serviceLocator<CoreServicesImpl>();

  @override
  Future<ImConversationResult?> getConversationList({
    required String nextSeq,
    required int count,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getConversationManager()
        .getConversationList(nextSeq: nextSeq, count: count);
    if (result.code == 0) {
      return result.data;
    } else {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
      return null;
    }
  }

  @override
  Future<ImCallback> pinConversation({
    required String conversationID,
    required bool isPinned,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getConversationManager()
        .pinConversation(conversationID: conversationID, isPinned: isPinned);
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImCallback> deleteConversation({
    required String conversationID,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getConversationManager()
        .deleteConversation(conversationID: conversationID);
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<void> setConversationListener(ImConversationListener? listener) {
    return ImSDKPlugin.imManager
        .getConversationManager()
        .setConversationListener(listener);
  }

  @override
  Future<ImConversation?> getConversation({
    required String conversationID,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getConversationManager()
        .getConversation(conversationID: conversationID);
    if (res.code == 0) {
      return res.data;
    } else {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
        ),
      );
    }
    return null;
  }

  @override
  Future<ImCallback> setConversationDraft({
    required String conversationID,
    String? draftText,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getConversationManager()
        .setConversationDraft(
          conversationID: conversationID,
          draftText: draftText,
        );
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImConversation?> getConversationListByConversationId({
    required String convID,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getConversationManager()
        .getConversationListByConversationIds(conversationIDList: [convID]);
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return (result.data != null && result.data!.isNotEmpty)
        ? result.data![0]
        : null;
  }

  @override
  Future<int> getTotalUnreadCount() async {
    final res = await ImSDKPlugin.imManager
        .getConversationManager()
        .getTotalUnreadMessageCount();
    if (res.code == 0) {
      return res.data ?? 0;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return 0;
  }
}
