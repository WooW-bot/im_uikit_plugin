// ignore_for_file: must_be_immutable, unused_import

import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_search_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_folder.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_item.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_show_all.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class ImUikitSearchMsg extends ImUikitStatelessWidget {
  List<ImMessageSearchResultItem?> msgList;
  int totalMsgCount;
  String keyword;
  final Function(ImConversation, ImMessage?) onTapConversation;
  final model = serviceLocator<UiSearchViewModel>();
  final Function(ImConversation, String) onEnterConversation;

  ImUikitSearchMsg({
    required this.msgList,
    required this.keyword,
    required this.totalMsgCount,
    super.key,
    required this.onTapConversation,
    required this.onEnterConversation,
  });

  Widget _renderShowALl(bool isShowMore) {
    return (isShowMore == true)
        ? ImUikitSearchShowAll(
            textShow: TIM_t("更多聊天记录"),
            onClick: () => {model.searchMsgByKey(keyword, false)},
          )
        : Container();
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    List<ImConversation?> _conversationList = Provider.of<UiSearchViewModel>(
      context,
    ).conversationList;

    if (msgList.isNotEmpty) {
      return ImUikitSearchFolder(
        folderName: TIM_t("聊天记录"),
        children: [
          ...msgList.map((conv) {
            ImConversation? conversation;
            final index = _conversationList.indexWhere(
              (item) => item!.conversationID == conv?.conversationID,
            );
            if (index > -1) {
              conversation = _conversationList[index]!;
            }
            if (conversation == null) {
              return Container();
            }
            final option1 = conv?.messageCount;
            return ImUikitSearchItem(
              onClick: () async {
                onEnterConversation(conversation!, keyword);
              },
              faceUrl: conversation.faceUrl ?? "",
              showName: conversation.showName ?? "",
              lineOne: conversation.showName ?? "",
              lineTwo: TIM_t_para("{{option1}}条相关聊天记录", "$option1条相关聊天记录")(
                option1: option1,
              ),
            );
          }).toList(),
          _renderShowALl(totalMsgCount > msgList.length),
        ],
      );
    } else {
      return Container();
    }
  }
}
