import 'dart:convert';
import 'dart:io';

import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_cloud_custom_data.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class UiChatModelTools {
  final UiChatGlobalModel globalModel = serviceLocator<UiChatGlobalModel>();
  final CoreServicesImpl _coreServices = serviceLocator<CoreServicesImpl>();

  OfflinePushInfo buildMessagePushInfo(
    ImMessage message,
    String convID,
    ConvType convType,
  ) {
    String createJSON(String convID) {
      return "{\"conversationID\": \"$convID\"}";
    }

    if (globalModel.chatConfig.offlinePushInfo != null) {
      final customData = globalModel.chatConfig.offlinePushInfo!(
        message,
        convID,
        convType,
      );
      if (customData != null) {
        return customData;
      }
    }

    String title = globalModel.chatConfig.notificationTitle;

    // If user provides null, use default ext.
    String ext = globalModel.chatConfig.notificationExt != null
        ? globalModel.chatConfig.notificationExt!(message, convID, convType) ??
              (convType == ConvType.c2c
                  ? createJSON("c2c_${message.sender}")
                  : createJSON("group_$convID"))
        : (convType == ConvType.c2c
              ? createJSON("c2c_${message.sender}")
              : createJSON("group_$convID"));

    String desc = message.userID ?? message.groupID ?? "";
    String messageSummary = "";
    var elemType = MessageElemType.fromValue(message.elemType);
    switch (elemType) {
      case MessageElemType.custom:
        messageSummary = TIM_t("自定义消息");
        break;
      case MessageElemType.face:
        messageSummary = TIM_t("表情消息");
        break;
      case MessageElemType.file:
        messageSummary = TIM_t("文件消息");
        break;
      case MessageElemType.groupTips:
        messageSummary = TIM_t("群提示消息");
        break;
      case MessageElemType.image:
        messageSummary = TIM_t("图片消息");
        break;
      case MessageElemType.location:
        messageSummary = TIM_t("位置消息");
        break;
      case MessageElemType.merger:
        messageSummary = TIM_t("合并转发消息");
        break;
      case MessageElemType.sound:
        messageSummary = TIM_t("语音消息");
        break;
      case MessageElemType.text:
        messageSummary = message.textElem!.text!;
        break;
      case MessageElemType.video:
        messageSummary = TIM_t("视频消息");
        break;
      case MessageElemType.none:
      case null:
    }

    if (globalModel.chatConfig.notificationBody != null) {
      desc =
          globalModel.chatConfig.notificationBody!(message, convID, convType) ??
          messageSummary;
    } else {
      desc = messageSummary;
    }

    return OfflinePushInfo(
      title: title,
      desc: desc,
      disablePush: false,
      ext: ext,
      iOSSound: globalModel.chatConfig.notificationIOSSound,
      androidSound: globalModel.chatConfig.notificationAndroidSound,
      ignoreIOSBadge: false,
      androidOPPOChannelID: globalModel.chatConfig.notificationOPPOChannelID,
      androidVIVOClassification: '1',
    );
  }

  ImMessage setUserInfoForMessage(ImMessage messageInfo, String? id) {
    final loginUserInfo = _coreServices.loginUserInfo;
    if (loginUserInfo != null) {
      messageInfo.faceUrl = loginUserInfo.faceUrl;
      messageInfo.nickName = loginUserInfo.nickName;
      messageInfo.sender = loginUserInfo.userId;
    }
    messageInfo.timestamp = (DateTime.now().millisecondsSinceEpoch / 1000)
        .ceil();
    messageInfo.isSelf = true;
    messageInfo.id = id;

    return messageInfo;
  }

  String getMessageSummary(
    ImMessage message,
    String? Function(ImMessage message)? abstractMessageBuilder,
  ) {
    final String? customAbstractMessage = abstractMessageBuilder != null
        ? abstractMessageBuilder(message)
        : null;
    if (customAbstractMessage != null) {
      return customAbstractMessage;
    }

    final elemType = MessageElemType.fromValue(message.elemType);
    switch (elemType) {
      case MessageElemType.face:
        return "[表情消息]";
      case MessageElemType.custom:
        return "[自定义消息]";
      case MessageElemType.file:
        return "[文件消息]";
      case MessageElemType.groupTips:
        return "[群消息]";
      case MessageElemType.image:
        return "[图片消息]";
      case MessageElemType.location:
        return "[位置消息]";
      case MessageElemType.merger:
        return "[合并消息]";
      case MessageElemType.none:
        return "[没有元素]";
      case MessageElemType.sound:
        return "[语音消息]";
      case MessageElemType.text:
        return message.textElem?.text ?? "[文本消息]";
      case MessageElemType.video:
        return "[视频消息]";
      default:
        return "";
    }
  }

  String getMessageAbstract(
    ImMessage message,
    String? Function(ImMessage message)? abstractMessageBuilder,
  ) {
    final messageAbstract = RepliedMessageAbstract(
      summary: getMessageSummary(message, abstractMessageBuilder),
      elemType: message.elemType,
      msgID: message.msgID,
      timestamp: message.timestamp,
      seq: message.seq,
    );
    return jsonEncode(messageAbstract.toJson());
  }

  Future<ImMessage?> getExistingMessageByID({
    required String msgID,
    required String conversationID,
    required ConvType conversationType,
  }) async {
    final currentHistoryMsgList =
        globalModel.messageListMap[conversationID] ?? [];
    final int targetIndex = currentHistoryMsgList.indexWhere((item) {
      return item.msgID == msgID;
    });

    if (targetIndex > -1 && currentHistoryMsgList.isNotEmpty) {
      return currentHistoryMsgList[targetIndex];
    } else {
      return null;
    }
  }

  Future<bool> hasZeroSize(String filePath) async {
    try {
      final file = File(filePath);
      final fileSize = await file.length();
      return fileSize == 0;
    } catch (e) {
      return false;
    }
  }
}
