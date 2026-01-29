// ignore_for_file: must_be_immutable

import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_search_view_model.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_folder.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_item.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_show_all.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class ImUikitSearchGroup extends StatefulWidget {
  List<ImGroupInfo> groupList;
  final Function(ImConversation, ImMessage?) onTapConversation;

  ImUikitSearchGroup({
    required this.groupList,
    super.key,
    required this.onTapConversation,
  });

  @override
  State<StatefulWidget> createState() => ImUikitSearchGroupState();
}

class ImUikitSearchGroupState extends ImUikitState<ImUikitSearchGroup> {
  bool isShowAll = false;
  int defaultShowLines = 3;

  Widget _renderShowALl(int currentLines) {
    return (isShowAll == false && currentLines > defaultShowLines)
        ? ImUikitSearchShowAll(
            textShow: TIM_t("全部群聊"),
            onClick: () => setState(() {
              isShowAll = true;
            }),
          )
        : Container();
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    List<ImConversation?> _conversationList = Provider.of<UiSearchViewModel>(
      context,
    ).conversationList;

    List<ImGroupInfo> filteredGroupResultList = widget.groupList.where((group) {
      int index = _conversationList.indexWhere(
        (conv) => group.groupID == conv?.groupID,
      );
      return index == -1 ? false : true;
    }).toList();

    List<ImGroupInfo> halfFilteredGroupResultList = isShowAll
        ? filteredGroupResultList
        : filteredGroupResultList.sublist(
            0,
            min(defaultShowLines, filteredGroupResultList.length),
          );

    if (filteredGroupResultList.isNotEmpty) {
      return ImUikitSearchFolder(
        folderName: TIM_t("群聊"),
        children: [
          ...halfFilteredGroupResultList.map((group) {
            int convIndex = _conversationList.indexWhere(
              (item) => group.groupID == item?.groupID,
            );
            ImConversation conversation = _conversationList[convIndex]!;
            return ImUikitSearchItem(
              onClick: () {
                widget.onTapConversation(conversation, null);
              },
              faceUrl: conversation.faceUrl ?? group.faceUrl ?? "",
              showName: "",
              lineOne:
                  conversation.showName ??
                  group.groupName ??
                  conversation.groupID ??
                  "",
            );
          }),
          _renderShowALl(filteredGroupResultList.length),
        ],
      );
    } else {
      return Container();
    }
  }
}
