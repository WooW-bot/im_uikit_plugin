import 'dart:async';
import 'dart:convert';

import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_chat_config.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_message_reaction/im_uikit_message_reaction_show_panel.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_text_field/special_text/default_special_text_span_builder.dart';
import 'package:im_uikit_plugin/ui/widgets/link_preview/link_preview_entry.dart';
import 'package:im_uikit_plugin/ui/widgets/link_preview/models/link_preview_content.dart';
import 'package:im_uikit_plugin/ui/widgets/link_preview/widgets/link_preview.dart';
import 'package:tim_ui_kit_sticker_plugin/utils/tim_custom_face_data.dart';

class ImUikitTextElem extends StatefulWidget {
  final ImMessage message;
  final bool isFromSelf;
  final bool isShowJump;
  final VoidCallback clearJump;
  final TextStyle? fontStyle;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? textPadding;
  final UiChatSeparateViewModel chatModel;
  final bool? isShowMessageReaction;
  final List<CustomEmojiFaceData> customEmojiStickerList;

  const ImUikitTextElem({
    super.key,
    required this.message,
    required this.isFromSelf,
    required this.isShowJump,
    required this.clearJump,
    this.fontStyle,
    this.borderRadius,
    this.isShowMessageReaction,
    this.backgroundColor,
    this.textPadding,
    required this.chatModel,
    this.customEmojiStickerList = const [],
  });

  @override
  State<StatefulWidget> createState() => _ImUikitTextElemState();
}

class _ImUikitTextElemState extends ImUikitState<ImUikitTextElem> {
  bool isShowJumpState = false;
  bool isShining = false;

  @override
  void initState() {
    super.initState();
    // get the link preview info
    _getLinkPreview();
  }

  @override
  void didUpdateWidget(ImUikitTextElem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message.msgID == null && widget.message.msgID != null) {
      _getLinkPreview();
    }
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
    Future.delayed(const Duration(milliseconds: 100), () {
      widget.clearJump();
    });
  }

  // get the link preview info
  _getLinkPreview() {
    if (widget.chatModel.chatConfig.urlPreviewType !=
        UrlPreviewType.previewCardAndHyperlink) {
      return;
    }
    try {
      if (widget.message.localCustomData != null &&
          widget.message.localCustomData!.isNotEmpty) {
        final String localJSON = widget.message.localCustomData!;
        final LocalCustomDataModel? localPreviewInfo =
            LocalCustomDataModel.fromMap(json.decode(localJSON));
        // If [localCustomData] is not empty, check if the link preview info exists
        if (localPreviewInfo == null || localPreviewInfo.isLinkPreviewEmpty()) {
          // If not exists, get it
          _initLinkPreview();
        }
      } else {
        // It [localCustomData] is empty, get the link info
        _initLinkPreview();
      }
    } catch (e) {
      return null;
    }
  }

  _initLinkPreview() async {
    // Get the link preview info from extension, let it update the message UI automatically by providing a [onUpdateMessage].
    // The `onUpdateMessage` can use the `updateMessage()` from the [ImUikitChatController] directly.
    LinkPreviewEntry.getFirstLinkPreviewContent(
      message: widget.message,
      onUpdateMessage: (message) {
        widget.chatModel.updateMessageFromController(
          msgID: widget.message.msgID!,
          message: message,
        );
      },
    );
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
    final borderRadius = widget.isFromSelf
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
    if ((widget.chatModel.jumpMsgID == widget.message.msgID)) {}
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

    final defaultStyle = widget.isFromSelf
        ? (theme.chatMessageItemFromSelfBgColor ??
              theme.lightPrimaryMaterialColor.shade50)
        : (theme.chatMessageItemFromOthersBgColor);

    final backgroundColor = isShowJumpState
        ? const Color.fromRGBO(245, 166, 35, 1)
        : (widget.backgroundColor ?? defaultStyle);

    return Container(
      padding: widget.textPadding ?? EdgeInsets.all(isDesktopScreen ? 12 : 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: widget.borderRadius ?? borderRadius,
      ),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                    checkHttpLink: true,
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
    );
  }
}
