import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/data_services/message/message_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/message.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_message_reaction/im_uikit_message_reaction_wrapper.dart';
import 'package:im_uikit_plugin/ui/widgets/video_screen.dart';
import 'package:im_uikit_plugin/ui/widgets/wide_popup.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:open_filex/open_filex.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';
import 'package:url_launcher/url_launcher.dart';

class ImUikitVideoElem extends StatefulWidget {
  final ImMessage message;
  final bool isShowJump;
  final VoidCallback? clearJump;
  final String? isFrom;
  final UiChatSeparateViewModel chatModel;
  final bool? isShowMessageReaction;

  const ImUikitVideoElem(
    this.message, {
    super.key,
    this.isShowJump = false,
    this.clearJump,
    this.isFrom,
    this.isShowMessageReaction,
    required this.chatModel,
  });

  @override
  State<StatefulWidget> createState() => _ImUikitVideoElemState();
}

class _ImUikitVideoElemState extends ImUikitState<ImUikitVideoElem> {
  final MessageService _messageService = serviceLocator<MessageService>();
  late ImVideoElem stateElement = widget.message.videoElem!;

  Widget errorDisplay(UiTheme? theme) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: Colors.black12),
      ),
      height: 100,
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.warning_amber_outlined,
              color: theme?.cautionColor,
              size: 16,
            ),
            Text(TIM_t("视频加载失败"), style: TextStyle(color: theme?.cautionColor)),
          ],
        ),
      ),
    );
  }

  Widget generateSnapshot(UiTheme theme, int height) {
    if (!PlatformUtils().isWeb) {
      final current = (DateTime.now().millisecondsSinceEpoch / 1000).ceil();
      final timeStamp = widget.message.timestamp ?? current;
      if (current - timeStamp < 300) {
        if (stateElement.snapshotPath != null &&
            stateElement.snapshotPath != '') {
          File imgF = File(stateElement.snapshotPath!);
          bool isExist = imgF.existsSync();
          if (isExist) {
            return Image.file(
              File(stateElement.snapshotPath!),
              fit: BoxFit.fitWidth,
            );
          }
        }
      }
    }

    if ((stateElement.snapshotUrl == null || stateElement.snapshotUrl == '') &&
        (stateElement.snapshotPath == null ||
            stateElement.snapshotPath == '')) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(width: 1, color: Colors.black12),
        ),
        height: double.parse(height.toString()),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LoadingAnimationWidget.staggeredDotsWave(
                color: theme.weakTextColor ?? Colors.grey,
                size: 28,
              ),
            ],
          ),
        ),
      );
    }
    return (!PlatformUtils().isWeb && stateElement.snapshotUrl == null ||
            widget.message.status == MessageStatus.sending.value)
        ? (stateElement.snapshotPath!.isNotEmpty
              ? Image.file(
                  File(stateElement.snapshotPath!),
                  fit: BoxFit.fitWidth,
                )
              : Image.file(
                  File(stateElement.localSnapshotUrl!),
                  fit: BoxFit.fitWidth,
                ))
        : (PlatformUtils().isWeb ||
              stateElement.localSnapshotUrl == null ||
              stateElement.localSnapshotUrl == "")
        ? Image.network(stateElement.snapshotUrl!, fit: BoxFit.fitWidth)
        : Image.file(
            File(stateElement.localSnapshotUrl!),
            fit: BoxFit.fitWidth,
          );
  }

  downloadMessageDetailAndSave() async {
    if (CommonUtils.checkString(widget.message.msgID) != null) {
      if (CommonUtils.checkString(widget.message.videoElem!.videoUrl) == null) {
        final response = await _messageService.getMessageOnlineUrl(
          msgID: widget.message.msgID!,
        );
        if (response.data != null) {
          widget.message.videoElem = response.data!.videoElem;
          Future.delayed(const Duration(microseconds: 10), () {
            setState(() => stateElement = response.data!.videoElem!);
          });
        }
      }
      if (!PlatformUtils().isWeb) {
        if (CommonUtils.checkString(widget.message.videoElem!.localVideoUrl) ==
                null ||
            !File(widget.message.videoElem!.localVideoUrl!).existsSync()) {
          _messageService.downloadMessage(
            msgID: widget.message.msgID!,
            messageType: 5,
            imageType: 0,
            isSnapshot: false,
          );
        }
        if (CommonUtils.checkString(
                  widget.message.videoElem!.localSnapshotUrl,
                ) ==
                null ||
            !File(widget.message.videoElem!.localSnapshotUrl!).existsSync()) {
          _messageService.downloadMessage(
            msgID: widget.message.msgID!,
            messageType: 5,
            imageType: 0,
            isSnapshot: true,
          );
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    downloadMessageDetailAndSave();
  }

  void launchDesktopFile(String path) {
    if (PlatformUtils().isWindows) {
      OpenFilex.open(path);
    } else {
      launchUrl(Uri.file(path));
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final theme = value.theme;
    final heroTag =
        "${widget.message.msgID ?? widget.message.id ?? widget.message.timestamp ?? DateTime.now().millisecondsSinceEpoch}${widget.isFrom}";

    return GestureDetector(
      onTap: () {
        if (PlatformUtils().isWeb) {
          final url =
              widget.message.videoElem?.videoUrl ??
              widget.message.videoElem?.videoPath ??
              "";
          UikitWidePopup.showMedia(
            context: context,
            mediaURL: url,
            onClickOrigin: () =>
                launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
          );
          return;
        }
        if (PlatformUtils().isDesktop) {
          final videoElem = widget.message.videoElem;
          if (videoElem != null) {
            final localVideoUrl = CommonUtils.checkString(
              videoElem.localVideoUrl,
            );
            final videoPath = CommonUtils.checkString(videoElem.videoPath);
            final videoUrl = videoElem.videoUrl;
            if (localVideoUrl != null) {
              launchDesktopFile(localVideoUrl);
              // todo
              // UikitWidePopup.showMedia(
              //     context: context,
              //     mediaPath: localVideoUrl,
              //     onClickOrigin: () => launchDesktopFile(localVideoUrl));
            } else if (videoPath != null && File(videoPath).existsSync()) {
              launchDesktopFile(videoPath);
              // todo
              // UikitWidePopup.showMedia(
              //     context: context,
              //     mediaPath: videoPath,
              //     onClickOrigin: () => launchDesktopFile(videoPath));
            } else if (CommonUtils.isTextNotEmpty(videoUrl)) {
              onImCallback(
                ImUikitCallback(
                  infoCode: 6660414,
                  infoRecommendText: TIM_t("正在下载中"),
                  type: CallbackType.info,
                ),
              );
            }
          }
        } else {
          Navigator.of(context).push(
            PageRouteBuilder(
              opaque: false, // set to false
              pageBuilder: (_, __, ___) => VideoScreen(
                message: widget.message,
                heroTag: heroTag,
                videoElement: stateElement,
              ),
            ),
          );
        }
      },
      child: Hero(
        tag: heroTag,
        child: ImUikitMessageReactionWrapper(
          chatModel: widget.chatModel,
          message: widget.message,
          isShowJump: widget.isShowJump,
          isShowMessageReaction: widget.isShowMessageReaction ?? true,
          clearJump: widget.clearJump,
          isFromSelf: widget.message.isSelf ?? true,
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(5)),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                double? positionRadio;
                if ((stateElement.snapshotWidth) != null &&
                    stateElement.snapshotHeight != null &&
                    stateElement.snapshotWidth != 0 &&
                    stateElement.snapshotHeight != 0) {
                  positionRadio =
                      (stateElement.snapshotWidth! /
                      stateElement.snapshotHeight!);
                }
                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: PlatformUtils().isWeb
                        ? 300
                        : constraints.maxWidth * 0.5,
                    maxHeight: min(constraints.maxHeight * 0.8, 300),
                    minHeight: 20,
                    minWidth: 20,
                  ),
                  child: Stack(
                    children: <Widget>[
                      if (positionRadio != null &&
                          (stateElement.snapshotUrl != null ||
                              stateElement.snapshotUrl != null))
                        AspectRatio(
                          aspectRatio: positionRadio,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.transparent,
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: generateSnapshot(
                              theme,
                              stateElement.snapshotHeight ?? 100,
                            ),
                          ),
                        ],
                      ),
                      if (widget.message.status !=
                                  MessageStatus.sending.value &&
                              (stateElement.snapshotUrl != null ||
                                  stateElement.snapshotPath != null) &&
                              stateElement.videoPath != null ||
                          stateElement.videoUrl != null)
                        Positioned.fill(
                          // alignment: Alignment.center,
                          child: Center(
                            child: Image.asset(
                              'images/play.png',
                              package: 'Common_cloud_chat_uikit',
                              height: 64,
                            ),
                          ),
                        ),
                      if (widget.message.videoElem?.duration != null &&
                          widget.message.videoElem!.duration! > 0)
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: Text(
                            MessageUtils.formatVideoTime(
                              widget.message.videoElem!.duration!,
                            ).toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
