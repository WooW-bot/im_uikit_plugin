import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/data_services/message/message_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/theme/ui_theme_view_model.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_face_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_file_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_image_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_reply_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_sound_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_text_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_video_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_merger_message_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_list/im_uikit_chat_history_message_list_item.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

import '../views/im_uikit_chat/im_uikit_cloud_custom_data.dart';

class MergerMessageScreen extends StatefulWidget {
  final UiChatSeparateViewModel model;
  final String msgID;
  final MessageItemBuilder? messageItemBuilder;

  const MergerMessageScreen({
    Key? key,
    required this.model,
    required this.msgID,
    this.messageItemBuilder,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => MergerMessageScreenState();
}

class MergerMessageScreenState extends ImUikitState<MergerMessageScreen> {
  final MessageService _messageService = serviceLocator<MessageService>();

  List<ImMessage> messageList = [];

  @override
  initState() {
    super.initState();
    initMessageList();
  }

  void initMessageList() async {
    final mergerMessageList = await _messageService.downloadMergerMessage(
      msgID: widget.msgID,
    );
    setState(() {
      messageList = mergerMessageList ?? [];
    });
  }

  bool isReplyMessage(ImMessage message) {
    final hasCustomData =
        message.cloudCustomData != null && message.cloudCustomData != "";
    if (hasCustomData) {
      try {
        final CloudCustomData messageCloudCustomData = CloudCustomData.fromJson(
          json.decode(
            CommonUtils.checkString(message.cloudCustomData) != null
                ? message.cloudCustomData!
                : "{}",
          ),
        );
        if (messageCloudCustomData.messageReply != null) {
          MessageRepliedData.fromJson(messageCloudCustomData.messageReply!);
          return true;
        }
        return false;
      } catch (error) {
        return false;
      }
    }
    return false;
  }

  Widget _getMsgItem(ImMessage message) {
    final type = MessageElemType.fromValue(message.elemType);
    final isFromSelf = message.isSelf ?? true;

    switch (type) {
      case MessageElemType.custom:
        if (widget.messageItemBuilder?.customMessageItemBuilder != null) {
          return widget.messageItemBuilder!.customMessageItemBuilder!(
            message,
            false,
            () {},
          )!;
        }
        return Text(TIM_t("[自定义]"));
      case MessageElemType.sound:
        if (widget.messageItemBuilder?.soundMessageItemBuilder != null) {
          return widget.messageItemBuilder!.soundMessageItemBuilder!(
            message,
            false,
            () {},
          )!;
        }
        return ImUikitSoundElem(
          chatModel: widget.model,
          isShowMessageReaction: false,
          message: message,
          soundElem: message.soundElem!,
          msgID: message.msgID ?? "",
          isFromSelf: isFromSelf,
          localCustomInt: message.localCustomInt,
        );
      case MessageElemType.text:
        if (isReplyMessage(message)) {
          if (widget.messageItemBuilder?.textReplyMessageItemBuilder != null) {
            return widget.messageItemBuilder!.textReplyMessageItemBuilder!(
              message,
              false,
              () {},
            )!;
          }
          return ImUikitReplyElem(
            isShowMessageReaction: false,
            chatModel: widget.model,
            message: message,
            scrollToIndex: () {},
            clearJump: () {},
          );
        }
        if (widget.messageItemBuilder?.textMessageItemBuilder != null) {
          return widget.messageItemBuilder!.textMessageItemBuilder!(
            message,
            false,
            () {},
          )!;
        }
        return ImUikitTextElem(
          chatModel: widget.model,
          message: message,
          isFromSelf: message.isSelf ?? true,
          clearJump: () {},
          isShowJump: false,
          isShowMessageReaction: false,
        );
      case MessageElemType.face:
        if (widget.messageItemBuilder?.faceMessageItemBuilder != null) {
          return widget.messageItemBuilder!.faceMessageItemBuilder!(
            message,
            false,
            () {},
          )!;
        }
        return ImUikitFaceElem(
          model: widget.model,
          isShowJump: false,
          isShowMessageReaction: false,
          path: message.faceElem?.data ?? "",
          message: message,
        );
      case MessageElemType.file:
        if (widget.messageItemBuilder?.fileMessageItemBuilder != null) {
          return widget.messageItemBuilder!.fileMessageItemBuilder!(
            message,
            false,
            () {},
          )!;
        }
        return ImUikitFileElem(
          chatModel: widget.model,
          isShowMessageReaction: false,
          message: message,
          messageID: message.msgID,
          fileElem: message.fileElem,
          isSelf: isFromSelf,
          isShowJump: false,
        );
      case MessageElemType.image:
        if (widget.messageItemBuilder?.imageMessageItemBuilder != null) {
          return widget.messageItemBuilder!.imageMessageItemBuilder!(
            message,
            false,
            () {},
          )!;
        }
        return ImUikitImageElem(
          chatModel: widget.model,
          isShowMessageReaction: false,
          message: message,
          isFrom: "merger",
          key: Key("${message.seq}_${message.timestamp}"),
        );
      case MessageElemType.video:
        if (widget.messageItemBuilder?.videoMessageItemBuilder != null) {
          return widget.messageItemBuilder!.videoMessageItemBuilder!(
            message,
            false,
            () {},
          )!;
        }
        return ImUikitVideoElem(
          message,
          chatModel: widget.model,
          isFrom: "merger",
          isShowMessageReaction: false,
        );
      case MessageElemType.location:
        if (widget.messageItemBuilder?.locationMessageItemBuilder != null) {
          return widget.messageItemBuilder!.locationMessageItemBuilder!(
            message,
            false,
            () {},
          )!;
        }
        return Text(TIM_t("[位置]"));
      case MessageElemType.merger:
        if (widget.messageItemBuilder?.mergerMessageItemBuilder != null) {
          return widget.messageItemBuilder!.mergerMessageItemBuilder!(
            message,
            false,
            () {},
          )!;
        }
        return ImUikitMergerElem(
          model: widget.model,
          isShowJump: false,
          isShowMessageReaction: false,
          message: message,
          mergerElem: message.mergerElem!,
          isSelf: isFromSelf,
          messageID: message.msgID!,
        );
      default:
        return Text(TIM_t("未知消息"));
    }
  }

  double getMaxWidth(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    return width - 150;
  }

  Widget _itemBuilder(ImMessage message, BuildContext context) {
    final faceUrl = message.faceUrl ?? "";
    final showName = message.nickName ?? message.userID ?? "";
    final theme = Provider.of<UiThemeViewModel>(context).theme;
    final isSelf = message.isSelf ?? false;
    return Container(
      margin: const EdgeInsets.only(top: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isSelf
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isSelf)
            SizedBox(
              width: 40,
              height: 40,
              child: Avatar(faceUrl: faceUrl, showName: showName),
            ),
          if (!isSelf) const SizedBox(width: 12),
          Column(
            crossAxisAlignment: isSelf
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                showName,
                style: TextStyle(fontSize: 12, color: theme.weakTextColor),
              ),
              const SizedBox(height: 4),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: getMaxWidth(context)),
                child: _getMsgItem(message),
              ),
            ],
          ),
          if (isSelf) const SizedBox(width: 12),
          if (isSelf)
            SizedBox(
              width: 40,
              height: 40,
              child: Avatar(faceUrl: faceUrl, showName: showName),
            ),
        ],
      ),
    );
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;

    Widget messageListPage() {
      return messageList.isEmpty
          ? Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LoadingAnimationWidget.staggeredDotsWave(
                        color: theme.weakTextColor ?? Colors.grey,
                        size: 48,
                      ),
                      const SizedBox(height: 20),
                      Text(TIM_t("消息列表加载中")),
                    ],
                  ),
                ),
              ],
            )
          : Container(
              padding: isDesktopScreen ? null : const EdgeInsets.all(16),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: messageList.length,
                itemBuilder: (context, index) {
                  final message = messageList[index];
                  return _itemBuilder(message, context);
                },
              ),
            );
    }

    return UikitScreenUtils.getDeviceWidget(
      context: context,
      desktopWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: messageListPage(),
      ),
      defaultWidget: Scaffold(
        appBar: AppBar(
          title: Text(
            TIM_t("聊天记录"),
            style: TextStyle(color: theme.appbarTextColor, fontSize: 17),
          ),
          shadowColor: theme.weakDividerColor,
          backgroundColor: theme.appbarBgColor ?? theme.primaryColor,
          iconTheme: IconThemeData(color: theme.appbarTextColor),
        ),
        body: messageListPage(),
      ),
    );
  }
}
