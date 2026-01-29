import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_self_info_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_cloud_custom_data.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_message_reaction/im_uikit_message_reaction_detail.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_message_reaction/im_uikit_message_reaction_show_item.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_message_reaction/im_uikit_message_reaction_utils.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class ImUikitMessageReactionShowPanel extends ImUikitStatelessWidget {
  /// current message
  final ImMessage message;

  ImUikitMessageReactionShowPanel({required this.message, super.key});

  final UiSelfInfoViewModel selfInfoModel =
      serviceLocator<UiSelfInfoViewModel>();

  void showMore(
    BuildContext context,
    List<ImGroupMemberFullInfo?>? memberList,
    Map<String, dynamic> messageReaction,
    int currentSticker,
    List<int> stickerList,
    UiChatSeparateViewModel model,
  ) async {
    _showCustomModalBottomSheet(
      context,
      memberList,
      messageReaction,
      currentSticker,
      stickerList,
      model,
    );
  }

  Future<Future<int?>> _showCustomModalBottomSheet(
    context,
    List<ImGroupMemberFullInfo?>? memberList,
    Map<String, dynamic> messageReaction,
    int currentSticker,
    List<int> stickerList,
    UiChatSeparateViewModel model,
  ) async {
    return showModalBottomSheet<int>(
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.66,
            minHeight: MediaQuery.of(context).size.height * 0.2,
          ),
          child: Column(
            children: [
              SizedBox(
                height: 50,
                child: Stack(
                  textDirection: TextDirection.rtl,
                  children: [
                    Center(
                      child: Text(
                        TIM_t("回应详情"),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.0,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1.0),
              Expanded(
                child: ImUikitMessageReactionDetail(
                  onTapAvatar: model.onTapAvatar,
                  stickerList: stickerList,
                  currentStickerIndex: stickerList.indexWhere(
                    (element) => element == currentSticker,
                  ),
                  memberList: memberList,
                  messageReaction: messageReaction,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    Map<String, dynamic> messageReaction = {};
    CloudCustomData messageCloudCustomData =
        MessageReactionUtils.getCloudCustomData(message);
    final UiChatSeparateViewModel model = Provider.of<UiChatSeparateViewModel>(
      context,
    );
    if (messageCloudCustomData.messageReaction != null &&
        messageCloudCustomData.messageReaction!.isNotEmpty) {
      messageReaction = messageCloudCustomData.messageReaction!;
    } else {
      return const SizedBox(width: 0, height: 0);
    }

    final List<int> messageReactionStickerList = [];

    messageReaction.forEach((key, value) {
      messageReactionStickerList.add(int.parse(key));
    });

    final filteredMessageReactionStickerList = messageReactionStickerList.where(
      (sticker) {
        if (messageReaction[sticker.toString()] == null ||
            messageReaction[sticker.toString()] is! List ||
            messageReaction[sticker.toString()].length == 0) {
          return false;
        }
        return true;
      },
    ).toList();

    final ConvType convType = model.conversationType ?? ConvType.c2c;
    List<ImGroupMemberFullInfo?> memberList = [];
    if (convType == ConvType.group) {
      memberList = model.groupMemberList ?? [];
    } else {
      final ImGroupMemberFullInfo selfInfo = ImGroupMemberFullInfo(
        userID: selfInfoModel.loginInfo?.userId ?? "",
        nickName: selfInfoModel.loginInfo?.nickName,
        faceUrl: selfInfoModel.loginInfo?.faceUrl,
      );

      final ImGroupMemberFullInfo targetInfo = ImGroupMemberFullInfo(
        userID: model.conversationID,
      );
      memberList = [selfInfo, model.currentChatUserInfo ?? targetInfo];
    }

    return filteredMessageReactionStickerList.isNotEmpty
        ? Container(
            margin: const EdgeInsets.only(top: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: (!PlatformUtils().isIOS) ? 12 : 8,
              children: [
                ...filteredMessageReactionStickerList.map((sticker) {
                  return ImUikitMessageReactionShowItem(
                    memberList: memberList,
                    message: message,
                    nameList: messageReaction[sticker.toString()],
                    sticker: sticker,
                    onShowDetail: (int sticker) {
                      showMore(
                        context,
                        memberList,
                        messageReaction,
                        sticker,
                        filteredMessageReactionStickerList,
                        model,
                      );
                    },
                  );
                }),
              ],
            ),
          )
        : const SizedBox(width: 0, height: 0);
  }
}
