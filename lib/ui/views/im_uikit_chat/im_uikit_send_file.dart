import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/data_services/core/im_uikit_wide_modal_operation_key.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/message.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_chat_file_icon.dart';
import 'package:im_uikit_plugin/ui/widgets/wide_popup.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';
import 'package:cross_file/cross_file.dart';
import 'package:path/path.dart' as path;
import 'package:url_launcher/url_launcher.dart';

String _getConvID(ImConversation conversation) {
  return (conversation.type == 1
          ? conversation.userID
          : conversation.groupID) ??
      "";
}

sendFileWithConfirmation({
  required List<XFile> files,
  required ImConversation conversation,
  required ConvType conversationType,
  required UiChatSeparateViewModel model,
  required UiTheme theme,
  required BuildContext context,
}) async {
  bool isCanSend = true;

  if (!PlatformUtils().isWeb) {
    files.map((e) => e.path).any((filePath) {
      final directory = Directory(filePath);
      final isDirectoryExists = directory.existsSync();
      if (isDirectoryExists) {
        isCanSend = false;
        return false;
      }
      return true;
    });
  } else {
    files.map((e) => e.name).any((fileName) {
      String fileExtension = path.extension(fileName);
      bool hasNoExtension = fileExtension.isEmpty;
      if (hasNoExtension) {
        isCanSend = false;
        return false;
      }
      return true;
    });
  }

  if (!isCanSend) {
    UikitWidePopup.showSecondaryConfirmDialog(
      text: TIM_t("无法发送，包含文件夹"),
      onConfirm: () {},
      operationKey: UikitWideModalOperationKey.unableToSendDueToFolders,
      context: context,
      theme: theme,
    );
    return;
  }

  final option1 =
      conversation.showName ??
      (conversationType == ConvType.group ? TIM_t("群聊") : TIM_t("对方"));
  UikitWidePopup.showPopupWindow(
    operationKey: UikitWideModalOperationKey.beforeSendScreenShot,
    context: context,
    isDarkBackground: false,
    width: 600,
    height: files.length < 4 ? 300 : 500,
    title: TIM_t_para("发送给{{option1}}", "发送给$option1")(option1: option1),
    child: (closeFunc) => Container(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Scrollbar(
              child: ListView.separated(
                itemBuilder: (BuildContext context, int index) {
                  final file = files[index];
                  final fileName = PlatformUtils().isWeb
                      ? file.name
                      : path.basename(file.path);
                  return Material(
                    color: theme.wideBackgroundColor,
                    child: InkWell(
                      onTap: () {
                        launchUrl(Uri.file(file.path));
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 20,
                        ),
                        child: Row(
                          children: [
                            ImUikitFileIcon(
                              size: 44,
                              fileFormat: fileName.split(
                                ".",
                              )[fileName.split(".").length - 1],
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                fileName,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: theme.darkTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                separatorBuilder: (BuildContext context, int index) {
                  return Divider(
                    height: 1,
                    thickness: 1,
                    color: theme.weakDividerColor,
                  );
                },
                itemCount: files.length,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              mainAxisSize: MainAxisSize.max,
              children: [
                OutlinedButton(
                  onPressed: () {
                    closeFunc();
                  },
                  child: Text(TIM_t("取消")),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () {
                    sendFiles(
                      files,
                      model,
                      conversation,
                      conversationType,
                      context,
                    );
                    closeFunc();
                  },
                  child: Text(TIM_t("发送")),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> sendFiles(
  List<XFile> files,
  UiChatSeparateViewModel model,
  ImConversation conversation,
  ConvType conversationType,
  BuildContext context,
) async {
  for (final file in files) {
    final fileName = file.name;
    final filePath = file.path;
    await MessageUtils.handleMessageError(
      model.sendFileMessage(
        fileName: fileName,
        filePath: filePath,
        convID: _getConvID(conversation),
        convType: conversationType,
      ),
      context,
    );
    await Future.delayed(const Duration(microseconds: 300));
  }
}

class ImUikitSendFile extends ImUikitStatelessWidget {
  final ImConversation conversation;

  ImUikitSendFile({required this.conversation, super.key});

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final theme = value.theme;
    final conversationType = conversation.type;
    final option1 =
        conversation.showName ??
        (conversationType == 2 ? TIM_t("群聊") : TIM_t("会话"));

    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        Expanded(
          child: Opacity(
            opacity: 0.85,
            child: Container(
              color: theme.wideBackgroundColor,
              padding: const EdgeInsets.all(40),
              child: DottedBorder(
                borderType: BorderType.RRect,
                radius: const Radius.circular(20),
                color: theme.primaryColor ?? theme.weakTextColor!,
                dashPattern: const [6, 3],
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.file_copy_outlined,
                            size: 60,
                            color: theme.primaryColor,
                          ),
                          const SizedBox(height: 40),
                          Text(
                            TIM_t_para("发送给{{option1}}", "发送给$option1")(
                              option1: option1,
                            ),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: theme.darkTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
