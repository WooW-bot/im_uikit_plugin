import 'dart:convert';

import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_self_info_view_model.dart';
import 'package:im_uikit_plugin/data_services/message/message_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_cloud_custom_data.dart';

class MessageReactionUtils {
  static final UiSelfInfoViewModel selfInfoModel =
      serviceLocator<UiSelfInfoViewModel>();
  static final MessageService _messageService =
      serviceLocator<MessageService>();

  static CloudCustomData getCloudCustomData(ImMessage message) {
    CloudCustomData messageCloudCustomData;
    try {
      messageCloudCustomData = CloudCustomData.fromJson(
        json.decode(
          CommonUtils.checkString(message.cloudCustomData) != null
              ? message.cloudCustomData!
              : "{}",
        ),
      );
    } catch (e) {
      messageCloudCustomData = CloudCustomData();
    }

    return messageCloudCustomData;
  }

  static Map<String, dynamic> getMessageReaction(ImMessage message) {
    return getCloudCustomData(message).messageReaction ?? {};
  }

  static Future<ImValueCallback<ImMessageChangeInfo>> clickOnSticker(
    ImMessage message,
    int sticker,
  ) async {
    final CloudCustomData messageCloudCustomData = getCloudCustomData(message);
    final Map<String, dynamic> messageReaction =
        messageCloudCustomData.messageReaction ?? {};
    List targetList = messageReaction["$sticker"] ?? [];
    if (targetList.contains(selfInfoModel.loginInfo!.userId!)) {
      targetList.remove(selfInfoModel.loginInfo!.userId!);
    } else {
      targetList = [selfInfoModel.loginInfo!.userId!, ...targetList];
    }
    messageReaction["$sticker"] = targetList;

    if (PlatformUtils().isWeb) {
      final decodedMessage = jsonDecode(message.messageFromWeb!);
      decodedMessage["cloudCustomData"] = jsonEncode(
        messageCloudCustomData.toMap(),
      );
      message.messageFromWeb = jsonEncode(decodedMessage);
    } else {
      message.cloudCustomData = json.encode(messageCloudCustomData.toMap());
    }
    return await _messageService.modifyMessage(message: message);
  }
}
