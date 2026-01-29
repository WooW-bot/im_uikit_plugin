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

class ImUikitSearchFriend extends StatefulWidget {
  List<ImFriendInfoResult> friendResultList;
  final Function(ImConversation, ImMessage?) onTapConversation;

  ImUikitSearchFriend({
    required this.friendResultList,
    super.key,
    required this.onTapConversation,
  });

  @override
  State<StatefulWidget> createState() => ImUikitSearchFriendState();
}

class ImUikitSearchFriendState extends ImUikitState<ImUikitSearchFriend> {
  bool isShowAll = false;
  int defaultShowLines = 3;

  Widget _renderShowALl(int currentLines) {
    return (isShowAll == false && currentLines > defaultShowLines)
        ? ImUikitSearchShowAll(
            textShow: TIM_t("全部联系人"),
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

    List<ImFriendInfoResult> filteredFriendResultList = widget.friendResultList
        .where((friend) {
          int index = _conversationList.indexWhere(
            (conv) => friend.friendInfo?.toId == conv?.userID,
          );
          return index == -1 ? false : true;
        })
        .toList();

    List<ImFriendInfoResult> halfFilteredFriendResultList = isShowAll
        ? filteredFriendResultList
        : filteredFriendResultList.sublist(
            0,
            min(defaultShowLines, filteredFriendResultList.length),
          );

    if (filteredFriendResultList.isNotEmpty) {
      return ImUikitSearchFolder(
        folderName: TIM_t("联系人"),
        children: [
          ...halfFilteredFriendResultList.map((conv) {
            int convIndex = _conversationList.indexWhere(
              (item) => conv.friendInfo?.toId == item?.userID,
            );
            ImConversation conversation = _conversationList[convIndex]!;
            late String? showNickName;
            if (conv.friendInfo?.remark != null &&
                conv.friendInfo?.remark != "") {
              showNickName = conv.friendInfo?.remark;
            } else if (conv.friendInfo?.userProfile?.nickName != null &&
                conv.friendInfo?.userProfile?.nickName != "") {
              showNickName = conv.friendInfo?.userProfile?.nickName;
            } else {
              showNickName = conv.friendInfo?.toId;
            }

            return ImUikitSearchItem(
              onClick: () {
                widget.onTapConversation(conversation, null);
              },
              faceUrl: conv.friendInfo?.userProfile?.faceUrl ?? "",
              showName: "",
              lineOne: conversation.userID!,
              lineTwo: "${TIM_t("昵称")}:${showNickName!}",
            );
          }),
          _renderShowALl(filteredFriendResultList.length),
        ],
      );
    } else {
      return Container();
    }
  }
}
