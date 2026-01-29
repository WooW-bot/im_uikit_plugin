import 'dart:async';
import 'dart:convert';
import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_chat_config.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_cloud_custom_data.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_face_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_file_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_image_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_video_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_merger_message_elem.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_message_reaction/im_uikit_message_reaction_show_panel.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_text_field/special_text/default_special_text_span_builder.dart';
import 'package:im_uikit_plugin/ui/widgets/link_preview/link_preview_entry.dart';
import 'package:im_uikit_plugin/ui/widgets/link_preview/models/link_preview_content.dart';
import 'package:im_uikit_plugin/ui/widgets/link_preview/widgets/link_preview.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';
import 'package:tim_ui_kit_sticker_plugin/utils/tim_custom_face_data.dart';

class ImUikitReplyElem extends StatefulWidget {
  final ImMessage message;
  final Function scrollToIndex;
  final bool isShowJump;
  final VoidCallback clearJump;
  final TextStyle? fontStyle;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? textPadding;
  final UiChatSeparateViewModel chatModel;
  final bool? isShowMessageReaction;
  final List<CustomEmojiFaceData> customEmojiStickerList;

  const ImUikitReplyElem({
    super.key,
    required this.message,
    required this.scrollToIndex,
    this.isShowJump = false,
    required this.clearJump,
    this.fontStyle,
    this.borderRadius,
    this.isShowMessageReaction,
    this.backgroundColor,
    this.textPadding,
    this.customEmojiStickerList = const [],
    required this.chatModel,
  });

  @override
  State<StatefulWidget> createState() => _ImUikitReplyElemState();
}

class _ImUikitReplyElemState extends ImUikitState<ImUikitReplyElem> {
  MessageRepliedData? repliedMessage;
  ImMessage? rawMessage;
  bool isShowJumpState = false;
  bool isShining = false;

  MessageRepliedData? _getRepliedMessage() {
    try {
      final CloudCustomData messageCloudCustomData = CloudCustomData.fromJson(
        json.decode(
          CommonUtils.checkString(widget.message.cloudCustomData) != null
              ? widget.message.cloudCustomData!
              : "{}",
        ),
      );
      if (messageCloudCustomData.messageReply != null) {
        final MessageRepliedData repliedMessage = MessageRepliedData.fromJson(
          messageCloudCustomData.messageReply!,
        );
        return repliedMessage;
      }
      return null;
    } catch (error) {
      return null;
    }
  }

  _getMessageByMessageID() async {
    final MessageRepliedData? cloudCustomData = _getRepliedMessage();
    if (cloudCustomData != null) {
      if (mounted) {
        setState(() {
          repliedMessage = cloudCustomData;
        });
      }

      final messageID = cloudCustomData.messageID;
      if (PlatformUtils().isWeb) {
        return;
      }
      ImMessage? message = await widget.chatModel.findMessage(messageID);
      if (message == null) {
        try {
          final RepliedMessageAbstract repliedMessageAbstract =
              RepliedMessageAbstract.fromJson(
                jsonDecode(cloudCustomData.messageAbstract),
              );
          if (repliedMessageAbstract.isNotEmpty) {
            message = ImMessage(
              elemType: 0,
              seq: repliedMessageAbstract.seq,
              timestamp: repliedMessageAbstract.timestamp,
              msgID: repliedMessageAbstract.msgID,
            );
          }
        } catch (e) {
          // ignore: avoid_print
          Logger.info(e.toString());
        }
      }
      if (message != null) {
        if (mounted) {
          setState(() {
            rawMessage = message;
          });
        }
      }
    }
  }

  Widget _defaultRawMessageText(String text, UiTheme? theme) {
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        color: theme?.weakTextColor,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  _renderMessageSummary(UiTheme? theme) {
    try {
      final RepliedMessageAbstract repliedMessageAbstract =
          RepliedMessageAbstract.fromJson(
            jsonDecode(repliedMessage?.messageAbstract ?? ""),
          );
      if (CommonUtils.checkString(repliedMessageAbstract.summary) != null) {
        return _defaultRawMessageText(repliedMessageAbstract.summary!, theme);
      }
      return _defaultRawMessageText(
        repliedMessage?.messageAbstract ?? TIM_t("[未知消息]"),
        theme,
      );
    } catch (e) {
      return _defaultRawMessageText(
        repliedMessage?.messageAbstract ?? TIM_t("[未知消息]"),
        theme,
      );
    }
  }

  (bool isRevoke, bool isRevokeByAdmin) isRevokeMessage(ImMessage message) {
    if (message.status == 6) {
      return (true, false);
    } else {
      try {
        final customData = jsonDecode(message.cloudCustomData ?? "{}");
        final isRevoke = customData["isRevoke"] ?? false;
        final revokeByAdmin = customData["revokeByAdmin"] ?? false;
        return (isRevoke, revokeByAdmin);
      } catch (e) {
        return (false, false);
      }
    }
  }

  _rawMessageBuilder(ImMessage? message, UiTheme? theme) {
    if (repliedMessage == null) {
      return const SizedBox(width: 0, height: 12);
    }
    if (message == null) {
      if (repliedMessage?.messageAbstract != null) {
        return _renderMessageSummary(theme);
      }
      return const SizedBox(width: 0, height: 12);
    }

    final revokeStatus = isRevokeMessage(message);
    final isRevokedMsg = revokeStatus.$1;
    final isAdminRevoke = revokeStatus.$2;

    if (isRevokedMsg) {
      return _defaultRawMessageText(
        isAdminRevoke ? TIM_t("[消息被管理员撤回]") : TIM_t("[消息被撤回]"),
        theme,
      );
    }

    final messageType = MessageElemType.fromValue(message.elemType);
    final isSelf = message.isSelf ?? true;
    final customAbstractMessage =
        widget.chatModel.abstractMessageBuilder != null
        ? widget.chatModel.abstractMessageBuilder!(message)
        : null;
    if (customAbstractMessage != null) {
      return _defaultRawMessageText(customAbstractMessage, theme);
    }
    switch (messageType) {
      case MessageElemType.custom:
        return _defaultRawMessageText(TIM_t("[自定义]"), theme);
      case MessageElemType.sound:
        return _defaultRawMessageText(TIM_t("[语音消息]"), theme);
      case MessageElemType.text:
        return _defaultRawMessageText(message.textElem?.text ?? "", theme);
      case MessageElemType.face:
        return ImUikitFaceElem(
          model: widget.chatModel,
          isShowJump: false,
          isShowMessageReaction: false,
          path: message.faceElem!.data ?? "",
          message: message,
        );
      case MessageElemType.file:
        return ImUikitFileElem(
          chatModel: widget.chatModel,
          isShowMessageReaction: false,
          message: message,
          messageID: message.msgID,
          fileElem: message.fileElem,
          isSelf: isSelf,
          isShowJump: false,
        );
      case MessageElemType.image:
        return ImUikitImageElem(
          chatModel: widget.chatModel,
          message: message,
          isFrom: "reply",
          isShowMessageReaction: false,
        );
      case MessageElemType.video:
        return ImUikitVideoElem(
          message,
          chatModel: widget.chatModel,
          isFrom: "reply",
          isShowMessageReaction: false,
        );
      case MessageElemType.location:
        return _defaultRawMessageText(TIM_t("[位置]"), theme);
      case MessageElemType.merger:
        return ImUikitMergerElem(
          model: widget.chatModel,
          isShowJump: false,
          isShowMessageReaction: false,
          message: message,
          mergerElem: message.mergerElem!,
          messageID: message.msgID ?? "",
          isSelf: isSelf,
        );
      default:
        return _renderMessageSummary(theme);
    }
  }

  @override
  void initState() {
    _getMessageByMessageID();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant ImUikitReplyElem oldWidget) {
    WidgetsBinding.instance.addPostFrameCallback((mag) {
      super.didUpdateWidget(oldWidget);
      _getMessageByMessageID();
    });
  }

  _showJumpColor() {
    if ((widget.chatModel.jumpMsgID != widget.message.msgID) &&
        (widget.message.msgID?.isNotEmpty ?? true)) {
      return;
    }
    isShining = true;
    int shineAmount = 6;
    setState(() {
      isShowJumpState = true;
    });
    Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (mounted) {
        setState(() {
          isShowJumpState = shineAmount.isOdd ? true : false;
        });
      }
      if (shineAmount == 0 || !mounted) {
        isShining = false;
        timer.cancel();
      }
      shineAmount--;
    });
    widget.clearJump();
  }

  void _jumpToRawMsg() {
    if (rawMessage?.status != MessageStatus.localRevoked.value &&
        rawMessage?.timestamp != null) {
      widget.scrollToIndex(rawMessage);
    } else {
      onImCallback(
        ImUikitCallback(
          type: CallbackType.info,
          infoRecommendText: TIM_t("无法定位到原消息"),
        ),
      );
    }
  }

  Widget? _renderPreviewWidget() {
    // If the link preview info from [localCustomData] is available, use it to render the preview card.
    // Otherwise, it will returns null.
    if (widget.message.localCustomData != null &&
        widget.message.localCustomData!.isNotEmpty) {
      try {
        final String localJSON = widget.message.localCustomData!;
        final LocalCustomDataModel? localPreviewInfo =
            LocalCustomDataModel.fromMap(json.decode(localJSON));
        if (localPreviewInfo != null &&
            !localPreviewInfo.isLinkPreviewEmpty()) {
          return Container(
            margin: const EdgeInsets.only(top: 8),
            child:
                // You can use this default widget [LinkPreviewWidget] to render preview card, or you can use custom widget.
                LinkPreviewWidget(linkPreview: localPreviewInfo),
          );
        } else {
          return null;
        }
      } catch (e) {
        return null;
      }
    } else {
      return null;
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final theme = value.theme;
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    if (widget.isShowJump) {
      if (!isShining) {
        Future.delayed(Duration.zero, () {
          _showJumpColor();
        });
      } else {
        if ((widget.chatModel.jumpMsgID == widget.message.msgID) &&
            (widget.message.msgID?.isNotEmpty ?? false)) {
          widget.clearJump();
        }
      }
    }

    final isFromSelf = widget.message.isSelf ?? true;

    final defaultStyle = isFromSelf
        ? (theme.chatMessageItemFromSelfBgColor ??
              theme.lightPrimaryMaterialColor.shade50)
        : (theme.chatMessageItemFromOthersBgColor);

    final backgroundColor = isShowJumpState
        ? const Color.fromRGBO(245, 166, 35, 1)
        : (defaultStyle ?? widget.backgroundColor);

    final borderRadius = isFromSelf
        ? const BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(2),
            bottomLeft: Radius.circular(10),
            bottomRight: Radius.circular(10),
          )
        : const BorderRadius.only(
            topLeft: Radius.circular(2),
            topRight: Radius.circular(10),
            bottomLeft: Radius.circular(10),
            bottomRight: Radius.circular(10),
          );
    final textWithLink = LinkPreviewEntry.getHyperlinksText(
      widget.message.textElem?.text ?? "",
      widget.chatModel.chatConfig.isSupportMarkdownForTextMessage,
      onLinkTap: widget.chatModel.chatConfig.onTapLink,
      isUseQQPackage:
          widget.chatModel.chatConfig.stickerPanelConfig?.useQQStickerPackage ??
          true,
      isUseTencentCloudChatPackage:
          widget
              .chatModel
              .chatConfig
              .stickerPanelConfig
              ?.useTencentCloudChatStickerPackage ??
          true,
      isUseTencentCloudChatPackageOldKeys:
          widget
              .chatModel
              .chatConfig
              .stickerPanelConfig
              ?.useTencentCloudChatStickerPackageOldKeys ??
          false,
      customEmojiStickerList: widget.customEmojiStickerList,
      isEnableTextSelection:
          widget.chatModel.chatConfig.isEnableTextSelection ?? false,
    );
    return Container(
      padding: widget.textPadding ?? EdgeInsets.all(isDesktopScreen ? 12 : 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: widget.borderRadius ?? borderRadius,
      ),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.6,
      ),
      child: GestureDetector(
        onTap: _jumpToRawMsg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              // 这里是引用的部分
              padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
              constraints: const BoxConstraints(minWidth: 120),
              decoration: const BoxDecoration(
                color: Color.fromRGBO(68, 68, 68, 0.05),
                border: Border(
                  left: BorderSide(
                    color: Color.fromRGBO(68, 68, 68, 0.1),
                    width: 2,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    repliedMessage != null
                        ? "${repliedMessage!.messageSender}:"
                        : "",
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.weakTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _rawMessageBuilder(rawMessage, theme),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // If the [elemType] is text message, it will not be null here.
            // You can render the widget from extension directly, with a [TextStyle] optionally.
            widget.chatModel.chatConfig.urlPreviewType != UrlPreviewType.none
                ? textWithLink!(
                    style:
                        widget.fontStyle ??
                        TextStyle(
                          fontSize: isDesktopScreen ? 14 : 16,
                          textBaseline: TextBaseline.ideographic,
                          height: widget.chatModel.chatConfig.textHeight,
                        ),
                  )
                : ExtendedText(
                    widget.message.textElem?.text ?? "",
                    softWrap: true,
                    style:
                        widget.fontStyle ??
                        TextStyle(
                          fontSize: isDesktopScreen ? 14 : 16,
                          height: widget.chatModel.chatConfig.textHeight,
                        ),
                    specialTextSpanBuilder: DefaultSpecialTextSpanBuilder(
                      isUseQQPackage:
                          widget
                              .chatModel
                              .chatConfig
                              .stickerPanelConfig
                              ?.useQQStickerPackage ??
                          true,
                      isUseTencentCloudChatPackage:
                          widget
                              .chatModel
                              .chatConfig
                              .stickerPanelConfig
                              ?.useTencentCloudChatStickerPackage ??
                          true,
                      isUseTencentCloudChatPackageOldKeys:
                          widget
                              .chatModel
                              .chatConfig
                              .stickerPanelConfig
                              ?.useTencentCloudChatStickerPackageOldKeys ??
                          false,
                      customEmojiStickerList: widget.customEmojiStickerList,
                      showAtBackground: true,
                    ),
                  ),
            // If the link preview info is available, render the preview card.
            if (_renderPreviewWidget() != null &&
                widget.chatModel.chatConfig.urlPreviewType ==
                    UrlPreviewType.previewCardAndHyperlink)
              _renderPreviewWidget()!,
            if (widget.isShowMessageReaction ?? true)
              ImUikitMessageReactionShowPanel(message: widget.message),
          ],
        ),
      ),
    );
  }
}
