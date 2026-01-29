// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_advanced_msg_listener.dart';
import 'package:im_sdk_plugin/models/im_message_download_progress.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/permission.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_file_icon.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_message_reaction/im_uikit_message_reaction_wrapper.dart';
import 'package:im_uikit_plugin/ui/widgets/textSize.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:open_filex/open_filex.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';
import 'package:universal_html/html.dart' as html;
import 'package:url_launcher/url_launcher.dart';

class ImUikitFileElem extends StatefulWidget {
  final String? messageID;
  final ImFileElem? fileElem;
  final bool isSelf;
  final bool isShowJump;
  final VoidCallback? clearJump;
  final ImMessage message;
  final bool? isShowMessageReaction;
  final UiChatSeparateViewModel chatModel;

  const ImUikitFileElem({
    super.key,
    required this.chatModel,
    required this.messageID,
    required this.fileElem,
    required this.isSelf,
    required this.isShowJump,
    this.clearJump,
    required this.message,
    this.isShowMessageReaction,
  });

  @override
  State<StatefulWidget> createState() => _ImUikitFileElemState();
}

class _ImUikitFileElemState extends ImUikitState<ImUikitFileElem> {
  String filePath = "";
  bool isWebDownloading = false;
  final UiChatGlobalModel model = serviceLocator<UiChatGlobalModel>();
  int downloadProgress = 0;
  ImAdvancedMsgListener? advancedMsgListener;
  final GlobalKey containerKey = GlobalKey();
  double? containerHeight;
  bool? _downloadFailed = false;

  @override
  void dispose() {
    if (advancedMsgListener != null) {
      ImSDKPlugin.imManager.getMessageManager().setAdvancedMsgListener(null);
      advancedMsgListener = null;
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (!PlatformUtils().isWeb) {
      Future.delayed(const Duration(microseconds: 10), () {
        hasFile();
      });
    }
  }

  Future<bool> addAdvancedMsgListenerForDownload() async {
    if (advancedMsgListener != null) {
      return false;
    }
    advancedMsgListener = ImAdvancedMsgListener(
      onMessageDownloadProgressCallback:
          (ImMessageDownloadProgress messageProgress) async {
            if (messageProgress.msgID == widget.message.msgID) {
              if (messageProgress.isError || messageProgress.errorCode != 0) {
                setState(() {
                  _downloadFailed = true;
                });
                return;
              }

              if (messageProgress.isFinish) {
                if (mounted) {
                  setState(() {
                    downloadProgress = 100;
                  });

                  if (advancedMsgListener != null) {
                    ImSDKPlugin.imManager
                        .getMessageManager()
                        .setAdvancedMsgListener(null);
                    advancedMsgListener = null;
                  }
                }
              } else {
                final currentProgress =
                    (messageProgress.currentSize /
                            messageProgress.totalSize *
                            100)
                        .floor();
                if (mounted && currentProgress > downloadProgress) {
                  setState(() {
                    downloadProgress = currentProgress;
                  });
                }
              }
            }
          },
    );
    await ImSDKPlugin.imManager.getMessageManager().setAdvancedMsgListener(
      advancedMsgListener!,
    );
    return true;
  }

  Future<String> getSavePath() async {
    String savePathWithAppPath =
        '/storage/emulated/0/Android/data/com.Common.flutter.tuikit/cache/${widget.message.msgID ?? ""}${widget.fileElem!.fileName!}';
    return savePathWithAppPath;
  }

  Future<bool> hasFile() async {
    if (PlatformUtils().isWeb) {
      return true;
    }
    String savePath =
        CommonUtils.checkString(
          model.getFileMessageLocation(widget.messageID),
        ) ??
        CommonUtils.checkString(widget.message.fileElem!.localUrl) ??
        widget.message.fileElem?.path ??
        '';

    File f = File(savePath);
    if (widget.messageID != null) {
      if (f.existsSync()) {
        filePath = savePath;
        if (downloadProgress != 100) {
          setState(() {
            downloadProgress = 100;
          });
        }
        if (model.getMessageProgress(widget.messageID) != 100) {
          model.setMessageProgress(widget.messageID!, 100);
        }
        if (advancedMsgListener != null) {
          ImSDKPlugin.imManager.getMessageManager().setAdvancedMsgListener(
            null,
          );
          advancedMsgListener = null;
        }
        return true;
      } else {
        model.setMessageProgress(widget.messageID!, 0);
      }
    }

    return false;
  }

  String showFileSize(int fileSize) {
    if (fileSize < 1024) {
      return "${fileSize}B";
    } else if (fileSize < 1024 * 1024) {
      return "${(fileSize / 1024).toStringAsFixed(2)}KB";
    } else if (fileSize < 1024 * 1024 * 1024) {
      return "${(fileSize / 1024 / 1024).toStringAsFixed(2)}MB";
    } else {
      return "${(fileSize / 1024 / 1024 / 1024).toStringAsFixed(2)}GB";
    }
  }

  addUrlToWaitingPath(UiTheme theme) async {
    if (widget.messageID != null) {
      model.addWaitingList(widget.messageID!);
    }
    if (model.getWaitingListLength() == 1) {
      await downloadFile(theme);
    }
  }

  checkIsWaiting() {
    bool res = false;
    try {
      if (widget.messageID!.isNotEmpty) {
        res = model.isWaiting(widget.messageID!);
      }
    } catch (err) {
      // err
    }
    return res;
  }

  downloadFile(UiTheme theme) async {
    if (PlatformUtils().isMobile) {
      if (PlatformUtils().isIOS) {
        if (!await Permissions.checkPermission(
          context,
          Permission.photosAddOnly.value,
          theme,
          false,
        )) {
          return;
        }
      } else {
        final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        if ((androidInfo.version.sdkInt) >= 33) {
        } else {
          var storage = await Permissions.checkPermission(
            context,
            Permission.storage.value,
          );
          if (!storage) {
            return;
          }
        }
      }
    }
    await model.downloadFile();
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

  tryOpenFile(context, theme) async {
    if (!PlatformUtils().isWeb &&
        (await hasZeroSize(filePath) || widget.message.status == 3)) {
      onImCallback(
        ImUikitCallback(
          type: CallbackType.info,
          infoRecommendText: "不支持 0KB 文件的传输",
          infoCode: 6660417,
        ),
      );
      return;
    }
    if (PlatformUtils().isMobile) {
      if (PlatformUtils().isIOS) {
        if (!await Permissions.checkPermission(
          context,
          Permission.photosAddOnly.value,
          theme!,
          false,
        )) {
          return;
        }
      } else {
        final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        if ((androidInfo.version.sdkInt) >= 33) {
        } else {
          var storage = await Permissions.checkPermission(
            context,
            Permission.storage.value,
          );
          if (!storage) {
            return;
          }
        }
      }
    }

    try {
      if (PlatformUtils().isDesktop && !PlatformUtils().isWindows) {
        launchUrl(Uri.file(filePath));
      } else {
        OpenFilex.open(filePath);
      }
      // ignore: empty_catches
    } catch (e) {
      OpenFilex.open(filePath);
    }
  }

  void downloadWebFile(String fileUrl) async {
    if (mounted) {
      setState(() {
        isWebDownloading = true;
      });
    }
    String fileName = Uri.parse(fileUrl).pathSegments.last;
    try {
      http.Response response = await http.get(
        Uri.parse(fileUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      );

      final html.AnchorElement downloadAnchor =
          html.document.createElement('a') as html.AnchorElement;

      final html.Blob blob = html.Blob([response.bodyBytes]);

      downloadAnchor.href = html.Url.createObjectUrlFromBlob(blob);
      downloadAnchor.download = widget.message.fileElem?.fileName ?? fileName;

      downloadAnchor.click();
    } catch (e) {
      html.AnchorElement(href: widget.fileElem?.path ?? "")
        ..setAttribute(
          "download",
          widget.message.fileElem?.fileName ?? fileName,
        )
        ..setAttribute("target", '_blank')
        ..style.display = "none"
        ..click();
    }
    if (mounted) {
      setState(() {
        isWebDownloading = false;
      });
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final theme = value.theme;
    final received = downloadProgress;
    final fileName = widget.fileElem!.fileName ?? "";
    final fileSize = widget.fileElem!.fileSize;
    final borderRadius = widget.isSelf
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
    String? fileFormat;
    if (widget.fileElem?.fileName != null &&
        widget.fileElem!.fileName!.isNotEmpty) {
      final String fileName = widget.fileElem!.fileName!;
      fileFormat = fileName.split(".")[max(fileName.split(".").length - 1, 0)];
    }
    final RenderBox? containerRenderBox =
        containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (containerRenderBox != null) {
      containerHeight = containerRenderBox.size.height;
    }

    return Row(
      key: containerKey,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isSelf && isWebDownloading)
          Container(
            margin: const EdgeInsets.only(top: 2),
            child: LoadingAnimationWidget.threeArchedCircle(
              color: theme.weakTextColor ?? Colors.grey,
              size: 20,
            ),
          ),
        ImUikitMessageReactionWrapper(
          chatModel: widget.chatModel,
          isShowJump: widget.isShowJump,
          clearJump: widget.clearJump,
          isFromSelf: widget.message.isSelf ?? true,
          isShowMessageReaction: widget.isShowMessageReaction ?? true,
          message: widget.message,
          child: GestureDetector(
            onTap: () async {
              try {
                if (PlatformUtils().isWeb) {
                  if (!isWebDownloading) {
                    downloadWebFile(widget.fileElem?.path ?? "");
                  }
                  return;
                }

                await addAdvancedMsgListenerForDownload();
                if (await hasFile()) {
                  if (received == 100) {
                    tryOpenFile(context, theme);
                  } else {
                    onImCallback(
                      ImUikitCallback(
                        type: CallbackType.info,
                        infoRecommendText: TIM_t("正在下载中"),
                        infoCode: 6660411,
                      ),
                    );
                  }
                  return;
                }
                if (checkIsWaiting()) {
                  onImCallback(
                    ImUikitCallback(
                      type: CallbackType.info,
                      infoRecommendText: TIM_t("已加入待下载队列，其他文件下载中"),
                      infoCode: 6660413,
                    ),
                  );
                  return;
                } else {
                  await addUrlToWaitingPath(theme);
                }
              } catch (e) {
                onImCallback(
                  ImUikitCallback(
                    type: CallbackType.info,
                    infoRecommendText: "文件处理异常",
                    infoCode: 6660416,
                  ),
                );
              }
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 72),
              child: Container(
                width: 170,
                decoration: BoxDecoration(
                  border: Border.all(
                    color:
                        theme.weakDividerColor ?? CommonColor.weakDividerColor,
                  ),
                  borderRadius: borderRadius,
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: borderRadius,
                      child: LinearProgressIndicator(
                        minHeight: ((containerHeight) ?? 72) - 6,
                        value: (received == 100 ? 0 : received) / 100,
                        backgroundColor: received == 100
                            ? theme.weakBackgroundColor
                            : Colors.white,
                        valueColor: AlwaysStoppedAnimation(
                          theme.lightPrimaryMaterialColor.shade50,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: widget.isSelf
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  constraints: const BoxConstraints(
                                    maxWidth: 160,
                                  ),
                                  child: LayoutBuilder(
                                    builder: (buildContext, boxConstraints) {
                                      return CustomText(
                                        fileName,
                                        width: boxConstraints.maxWidth,
                                        maxLines: 1,
                                        style: TextStyle(
                                          color: theme.darkTextColor,
                                          fontSize: 16,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                if (fileSize != null)
                                  Text(
                                    showFileSize(fileSize),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: theme.weakTextColor,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          ImUikitFileIcon(fileFormat: fileFormat),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (!widget.isSelf && isWebDownloading)
          Container(
            margin: const EdgeInsets.only(top: 2),
            child: LoadingAnimationWidget.threeArchedCircle(
              color: theme.weakTextColor ?? Colors.grey,
              size: 20,
            ),
          ),
      ],
    );
  }
}
