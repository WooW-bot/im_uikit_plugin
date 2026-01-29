import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_advanced_msg_listener.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_conversation_view_model.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/message/message_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/ui/utils/error_message_converter.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';

class MessageServiceImpl extends MessageService {
  final CoreServicesImpl _coreService = serviceLocator<CoreServicesImpl>();
  final Map<String, List<ImMessage>> messageListMap = {};
  final Map<String, List<ImMessage>> sendingMessage = {};

  @override
  Future<MessageListResponse> getHistoryMessageListV2({
    HistoryMsgGetType getType = HistoryMsgGetType.localOlder,
    String? userID,
    String? groupID,
    int lastMsgSeq = -1,
    required int count,
    String? lastMsgID,
    List<int>? messageTypeList,
  }) async {
    bool haveMoreData = true;
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .getHistoryMessageList(
          count: count,
          getType: getType,
          userID: userID,
          groupID: groupID,
          lastMsgID: lastMsgID,
          lastMsgSeq: lastMsgSeq,
          messageTypeList: messageTypeList,
        );
    final List<ImMessage> responseMessageList = res.data ?? [];
    final conversationID = userID ?? groupID;
    final cachedMessageList = messageListMap[conversationID];
    List<ImMessage> combinedMessageList = [];
    // 加载更多
    if (lastMsgID != null && cachedMessageList != null) {
      combinedMessageList = [...cachedMessageList, ...responseMessageList];
      // 首次加载
    } else {
      final bool existSendingMessage =
          sendingMessage[conversationID] != null &&
          sendingMessage[conversationID]!.isNotEmpty;
      // 存在未发送完成的消息
      if (existSendingMessage) {
        combinedMessageList = [
          ...sendingMessage[conversationID]!,
          ...responseMessageList,
        ];
      } else {
        sendingMessage.remove(conversationID);
        combinedMessageList = responseMessageList;
      }
    }
    if (res.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
        ),
      );
    }
    if (responseMessageList.isEmpty ||
        (!PlatformUtils().isWeb && responseMessageList.length < count) ||
        (PlatformUtils().isWeb &&
            responseMessageList.length < min(count, 20))) {
      haveMoreData = false;
    } else {
      haveMoreData = true;
    }
    return MessageListResponse(
      haveMoreData: haveMoreData,
      data: combinedMessageList,
    );
  }

  @override
  Future<List<ImMessage>> getHistoryMessageList({
    HistoryMsgGetType getType = HistoryMsgGetType.localOlder,
    String? userID,
    String? groupID,
    int lastMsgSeq = -1,
    required int count,
    String? lastMsgID,
    List<int>? messageTypeList,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .getHistoryMessageList(
          count: count,
          getType: getType,
          userID: userID,
          groupID: groupID,
          lastMsgID: lastMsgID,
          lastMsgSeq: lastMsgSeq,
          messageTypeList: messageTypeList,
        );
    final reponseMessageList = res.data ?? [];
    if (res.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
        ),
      );
    }
    return reponseMessageList;
  }

  @override
  Future<ImMessageListResult?> getHistoryMessageListWithComplete({
    HistoryMsgGetType getType = HistoryMsgGetType.localOlder,
    String? userID,
    String? groupID,
    int lastMsgSeq = 0,
    required int count,
    String? lastMsgID,
    List<int>? messageTypeList,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .getHistoryMessageListV2(
          count: count,
          getType: getType,
          userID: userID,
          groupID: groupID,
          lastMsgID: lastMsgID,
          lastMsgSeq: lastMsgSeq,
          messageTypeList: messageTypeList,
        );
    final responseMessageList = res.data;
    if (res.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
        ),
      );
    }
    return responseMessageList;
  }

  @override
  Future<void> setAdvancedMsgListener(ImAdvancedMsgListener? listener) {
    return ImSDKPlugin.imManager.getMessageManager().setAdvancedMsgListener(
      listener,
    );
  }

  @override
  Future<ImValueCallback<ImGroupMessageReadMemberList>>
  getGroupMessageReadMemberList({
    required String messageID,
    required GetGroupMessageReadMemberListFilter filter,
    int nextSeq = 0,
    int count = 100,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .getGroupMessageReadMemberList(
          messageID: messageID,
          filter: filter,
          nextSeq: nextSeq,
          count: count,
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
  Future<ImValueCallback<List<ImMessageReceipt>>> getMessageReadReceipts({
    required List<String> messageIDList,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .getMessageReadReceipts(messageIDList: messageIDList);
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
  Future<ImCallback> sendMessageReadReceipts({
    required List<String> messageIDList,
  }) async {
    return _retryMarkMessageAsRead(
      action: () {
        return ImSDKPlugin.imManager
            .getMessageManager()
            .sendMessageReadReceipts(messageIDList: messageIDList);
      },
    );
  }

  @override
  Future<ImMsgCreateInfoResult?> createTextMessage({
    required String text,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createTextMessage(text: text);
    if (res.code == 0) {
      final messageResult = res.data;
      return messageResult;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImMsgCreateInfoResult?> createCustomMessage({
    required String data,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createCustomMessage(data: data);
    if (res.code == 0) {
      final messageResult = res.data;
      return messageResult;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImMsgCreateInfoResult?> createFaceMessage({
    required int index,
    required String data,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createFaceMessage(index: index, data: data);
    if (res.code == 0) {
      final messageResult = res.data;
      return messageResult;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImValueCallback<ImMessage>> reSendMessage({
    required String msgID,
    bool? onlineUserOnly,
  }) async {
    final res = await ImSDKPlugin.imManager.getMessageManager().reSendMessage(
      msgID: msgID,
      onlineUserOnly: onlineUserOnly ?? false,
    );
    if (res.code != 0) {
      String recommendText = ErrorMessageConverter.getErrorMessage(res.code);
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
          infoRecommendText: recommendText,
        ),
      );
    }
    return res;
  }

  @override
  Future<ImMsgCreateInfoResult?> createTextAtMessage({
    required String text,
    required List<String> atUserList,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createTextAtMessage(text: text, atUserList: atUserList);
    if (res.code == 0) {
      final messageResult = res.data;
      return messageResult;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImMsgCreateInfoResult?> createImageMessage({
    String? imageName,
    String? imagePath,
    dynamic inputElement,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createImageMessage(
          imageName: imageName,
          imagePath: imagePath ?? "",
          inputElement: inputElement,
        );
    if (res.code == 0) {
      return res.data;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImMsgCreateInfoResult?> createSoundMessage({
    required String soundPath,
    required int duration,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createSoundMessage(soundPath: soundPath, duration: duration);
    if (res.code == 0) {
      return res.data;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImValueCallback<ImMessage>> sendMessage({
    required String id, // 自己创建的ID
    required String receiver,
    required String groupID,
    MessagePriority priority = MessagePriority.normal,
    bool onlineUserOnly = false,
    bool isExcludedFromUnreadCount = false,
    bool needReadReceipt = false,
    OfflinePushInfo? offlinePushInfo,
    String? cloudCustomData,
    String? localCustomData,
    bool isExcludedFromContentModeration = false,
  }) async {
    final result = await ImSDKPlugin.imManager.getMessageManager().sendMessage(
      id: id,
      receiver: receiver,
      groupID: groupID,
      priority: priority,
      onlineUserOnly: onlineUserOnly,
      offlinePushInfo: offlinePushInfo,
      needReadReceipt: needReadReceipt,
      localCustomData: localCustomData,
      cloudCustomData: cloudCustomData,
      isExcludedFromContentModeration: isExcludedFromContentModeration,
      isExcludedFromUnreadCount: isExcludedFromUnreadCount,
    );
    if (result.code != 0) {
      String recommendText = ErrorMessageConverter.getErrorMessage(result.code);
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
          infoRecommendText: recommendText,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImCallback> deleteMessageFromLocalStorage({
    required String msgID,
    Object? webMessageInstance,
  }) async {
    ImCallback result;
    if (kIsWeb) {
      result = await ImSDKPlugin.imManager.getMessageManager().deleteMessages(
        msgIDs: [],
        webMessageInstanceList: [webMessageInstance],
      );
    } else {
      result = await ImSDKPlugin.imManager
          .getMessageManager()
          .deleteMessageFromLocalStorage(msgID: msgID);
    }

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
  Future<ImCallback> revokeMessage({
    required String msgID,
    Object? webMessageInstance,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .revokeMessage(msgID: msgID, webMessageInstance: webMessageInstance);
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
  Future<ImCallback> clearC2CHistoryMessage({required String userID}) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .clearC2CHistoryMessage(userID: userID);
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
  Future<ImCallback> clearGroupHistoryMessage({required String groupID}) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .clearGroupHistoryMessage(groupID: groupID);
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

  Future<ImCallback> _retryMarkMessageAsRead({
    required Future<ImCallback> Function() action,
    int retries = 3,
  }) async {
    ImCallback result;
    int attempts = 0;
    do {
      result = await action();
      if (result.code == 0) {
        return result;
      }
      attempts++;
      await Future.delayed(const Duration(milliseconds: 500));
    } while (attempts < retries);

    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: result.msg,
        errorCode: result.code,
      ),
    );

    return result;
  }

  @override
  Future<ImCallback> markC2CMessageAsRead({required String userID}) {
    return _retryMarkMessageAsRead(
      action: () {
        return ImSDKPlugin.imManager
            .getConversationManager()
            .cleanConversationUnreadMessageCount(
              conversationID:
                  "${UiConversationViewModel.conversationC2CPrefix}$userID",
              cleanTimestamp: 0,
              cleanSequence: 0,
            );
      },
    );
  }

  @override
  Future<ImCallback> markGroupMessageAsRead({required String groupID}) {
    return _retryMarkMessageAsRead(
      action: () {
        return ImSDKPlugin.imManager
            .getConversationManager()
            .cleanConversationUnreadMessageCount(
              conversationID:
                  "${UiConversationViewModel.conversationGroupPrefix}$groupID",
              cleanTimestamp: 0,
              cleanSequence: 0,
            );
      },
    );
  }

  @override
  Future<List<ImMessage>?> downloadMergerMessage({
    required String msgID,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .downloadMergerMessage(msgID: msgID);
    if (res.code == 0) {
      return res.data;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImMsgCreateInfoResult?> createForwardMessage({
    required String msgID,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createForwardMessage(msgID: msgID);
    if (res.code == 0) {
      return res.data;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImMsgCreateInfoResult?> createMergerMessage({
    required List<String> msgIDList,
    required String title,
    required List<String> abstractList,
    required String compatibleText,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createMergerMessage(
          msgIDList: msgIDList,
          title: title,
          abstractList: abstractList,
          compatibleText: compatibleText,
        );
    if (res.code == 0) {
      return res.data;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImCallback> deleteMessages({
    required List<String> msgIDs,
    List<dynamic>? webMessageInstanceList,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .deleteMessages(
          msgIDs: msgIDs,
          webMessageInstanceList: webMessageInstanceList,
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
  Future<ImMsgCreateInfoResult?> createVideoMessage({
    String? videoPath,
    String? type,
    int? duration,
    String? snapshotPath,
    dynamic inputElement,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createVideoMessage(
          videoFilePath: videoPath ?? "",
          type: type ?? "",
          duration: duration ?? 1,
          snapshotPath: snapshotPath ?? "",
          inputElement: inputElement,
        );
    if (res.code == 0) {
      return res.data;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImMsgCreateInfoResult?> createFileMessage({
    String? filePath,
    required String fileName,
    dynamic inputElement,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createFileMessage(
          filePath: filePath ?? "",
          fileName: fileName,
          inputElement: inputElement,
        );
    if (res.code == 0) {
      return res.data;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImMsgCreateInfoResult?> createLocationMessage({
    required String desc,
    required double longitude,
    required double latitude,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getMessageManager()
        .createLocationMessage(
          desc: desc,
          longitude: longitude,
          latitude: latitude,
        );
    if (res.code == 0) {
      return res.data;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImValueCallback<ImMessageSearchResult>> searchLocalMessages({
    required ImMessageSearchParam searchParam,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .searchLocalMessages(searchParam: searchParam);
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
  Future<List<ImMessage>?> findMessages({
    required List<String> messageIDList,
  }) async {
    final res = await ImSDKPlugin.imManager.getMessageManager().findMessages(
      messageIDList: messageIDList,
    );
    if (res.code == 0) {
      return res.data;
    }
    _coreService.callOnCallback(
      ImUikitCallback(
        type: CallbackType.apiError,
        errorMsg: res.msg,
        errorCode: res.code,
      ),
    );
    return null;
  }

  @override
  Future<ImCallback> setLocalCustomInt({
    required String msgID,
    required int localCustomInt,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .setLocalCustomInt(msgID: msgID, localCustomInt: localCustomInt);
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
  Future<ImCallback> setC2CReceiveMessageOpt({
    required List<String> userIDList,
    required ReceiveMsgOptEnum opt,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .setC2CReceiveMessageOpt(userIDList: userIDList, opt: opt);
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
  Future<ImCallback> setGroupReceiveMessageOpt({
    required String groupID,
    required ReceiveMsgOptEnum opt,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .setGroupReceiveMessageOpt(groupID: groupID, opt: opt);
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
  Future<ImValueCallback<ImMessageChangeInfo>> modifyMessage({
    required ImMessage message,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .modifyMessage(message: message);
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
  Future<ImCallback> setLocalCustomData({
    required String msgID,
    required String localCustomData,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .setLocalCustomData(msgID: msgID, localCustomData: localCustomData);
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
  Future<ImValueCallback<ImMessageOnlineUrl>> getMessageOnlineUrl({
    required String msgID,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .getMessageOnlineUrl(msgID: msgID);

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
  Future<ImCallback> downloadMessage({
    required String msgID,
    required int messageType,
    required int imageType,
    required bool isSnapshot,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .downloadMessage(
          msgID: msgID,
          messageType: messageType,
          imageType: imageType,
          isSnapshot: isSnapshot,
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
  Future<String> translateText(String text, String target) async {
    final result = await ImSDKPlugin.imManager
        .getMessageManager()
        .translateText(texts: [text], targetLanguage: target);
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result.data?[text] ?? "";
  }
}
