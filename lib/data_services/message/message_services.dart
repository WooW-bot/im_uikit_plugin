import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_advanced_msg_listener.dart';

class MessageListResponse {
  final bool haveMoreData;
  final List<ImMessage> data;

  MessageListResponse({required this.haveMoreData, required this.data});
}

abstract class MessageService {
  Future<List<ImMessage>> getHistoryMessageList({
    HistoryMsgGetType getType = HistoryMsgGetType.localOlder,
    String? userID,
    String? groupID,
    int lastMsgSeq,
    required int count,
    String? lastMsgID,
    List<int>? messageTypeList,
  });

  Future<ImMessageListResult?> getHistoryMessageListWithComplete({
    HistoryMsgGetType getType = HistoryMsgGetType.localOlder,
    String? userID,
    String? groupID,
    int lastMsgSeq,
    required int count,
    String? lastMsgID,
    List<int>? messageTypeList,
  });

  Future<MessageListResponse> getHistoryMessageListV2({
    HistoryMsgGetType getType = HistoryMsgGetType.localOlder,
    String? userID,
    String? groupID,
    int lastMsgSeq,
    required int count,
    String? lastMsgID,
    List<int>? messageTypeList,
  });

  Future setAdvancedMsgListener(ImAdvancedMsgListener? listener);

  Future<ImMsgCreateInfoResult?> createTextMessage({required String text});

  Future<ImMsgCreateInfoResult?> createFaceMessage({
    required int index,
    required String data,
  });

  Future<ImMsgCreateInfoResult?> createCustomMessage({required String data});

  Future<ImMsgCreateInfoResult?> createTextAtMessage({
    required String text,
    required List<String> atUserList,
  });

  Future<ImValueCallback<ImMessage>> sendMessage({
    required String id, // 自己创建的ID
    required String receiver,
    required String groupID,
    MessagePriority priority = MessagePriority.normal,
    bool onlineUserOnly = false,
    bool isExcludedFromUnreadCount = false,
    bool needReadReceipt = false,
    OfflinePushInfo? offlinePushInfo,
    String? cloudCustomData, // 云自定义消息字段，只能在消息发送前添加
    String? localCustomData,
    bool isExcludedFromContentModeration,
  });

  Future<ImValueCallback<ImMessage>> reSendMessage({
    required String msgID,
    bool onlineUserOnly,
  });

  Future<ImValueCallback<ImMessageChangeInfo>> modifyMessage({
    required ImMessage message,
  });

  Future<ImMsgCreateInfoResult?> createImageMessage({
    String? imageName,
    String? imagePath,
    dynamic inputElement,
  });

  Future<ImMsgCreateInfoResult?> createVideoMessage({
    String? videoPath = "",
    String? type = "",
    int? duration = 0,
    String? snapshotPath = "",
    dynamic inputElement,
  });

  Future<ImMsgCreateInfoResult?> createFileMessage({
    String? filePath,
    required String fileName,
    dynamic inputElement,
  });

  Future<ImMsgCreateInfoResult?> createLocationMessage({
    required String desc,
    required double longitude,
    required double latitude,
  });

  Future<ImMsgCreateInfoResult?> createSoundMessage({
    required String soundPath,
    required int duration,
  });

  Future<ImMsgCreateInfoResult?> createForwardMessage({required String msgID});

  Future<ImMsgCreateInfoResult?> createMergerMessage({
    required List<String> msgIDList,
    required String title,
    required List<String> abstractList,
    required String compatibleText,
  });

  Future<ImCallback> deleteMessageFromLocalStorage({
    required String msgID,
    Object? webMessageInstance,
  });

  Future<ImCallback> revokeMessage({
    required String msgID,
    Object? webMessageInstance,
  });

  Future<ImCallback> clearC2CHistoryMessage({required String userID});

  Future<ImCallback> clearGroupHistoryMessage({required String groupID});

  Future<ImCallback> markC2CMessageAsRead({required String userID});

  Future<ImCallback> markGroupMessageAsRead({required String groupID});

  Future<List<ImMessage>?> downloadMergerMessage({required String msgID});

  Future<ImCallback> deleteMessages({
    required List<String> msgIDs,
    List<dynamic>? webMessageInstanceList,
  });

  Future<List<ImMessage>?> findMessages({required List<String> messageIDList});

  Future<ImValueCallback<ImMessageSearchResult>> searchLocalMessages({
    required ImMessageSearchParam searchParam,
  });

  Future<ImCallback> setLocalCustomInt({
    required String msgID,
    required int localCustomInt,
  });

  Future<ImCallback> setLocalCustomData({
    required String msgID,
    required String localCustomData,
  });

  Future<ImCallback> setC2CReceiveMessageOpt({
    required List<String> userIDList,
    required ReceiveMsgOptEnum opt,
  });

  Future<ImCallback> setGroupReceiveMessageOpt({
    required String groupID,
    required ReceiveMsgOptEnum opt,
  });

  Future<ImValueCallback<ImGroupMessageReadMemberList>>
  getGroupMessageReadMemberList({
    required String messageID,
    required GetGroupMessageReadMemberListFilter filter,
    int nextSeq = 0,
    int count = 100,
  });

  Future<ImValueCallback<List<ImMessageReceipt>>> getMessageReadReceipts({
    required List<String> messageIDList,
  });

  Future<ImCallback> sendMessageReadReceipts({
    required List<String> messageIDList,
  });

  Future<ImValueCallback<ImMessageOnlineUrl>> getMessageOnlineUrl({
    required String msgID,
  });

  Future<ImCallback> downloadMessage({
    required String msgID,
    required int messageType,
    required int imageType, // 图片类型，仅messageType为图片消息是有效
    required bool isSnapshot, // 是否是视频封面，仅messageType为视频消息是有效
  });

  Future<String> translateText(String text, String target);
}
