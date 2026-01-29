import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/widgets/group_member_list.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

GlobalKey<_DeleteGroupMemberPageState> deleteGroupMemberKey = GlobalKey();

class DeleteGroupMemberPage extends StatefulWidget {
  final UiGroupProfileModel model;
  final VoidCallback? onClose;

  const DeleteGroupMemberPage({super.key, required this.model, this.onClose});

  @override
  State<StatefulWidget> createState() => _DeleteGroupMemberPageState();
}

class _DeleteGroupMemberPageState extends ImUikitState<DeleteGroupMemberPage> {
  List<ImGroupMemberFullInfo> selectedGroupMember = [];
  List<ImGroupMemberFullInfo?>? searchMemberList;

  bool isSearchTextExist(String? searchText) {
    return searchText != null && searchText != "";
  }

  handleSearchGroupMembers(String searchText, context) async {
    searchText = searchText;
    List<ImGroupMemberFullInfo?> currentGroupMember =
        Provider.of<UiGroupProfileModel>(
          context,
          listen: false,
        ).groupMemberList;
    final res = await widget.model.searchGroupMember(
      ImGroupMemberSearchParam(
        keywordList: [searchText],
        groupIDList: [widget.model.groupInfo!.groupID],
      ),
    );

    if (res.code == 0) {
      List<ImGroupMemberFullInfo?> list = [];
      final searchResult = res.data!.groupMemberSearchResultItems!;
      searchResult.forEach((key, value) {
        if (value is List) {
          for (ImGroupMemberFullInfo item in value) {
            list.add(item);
          }
        }
      });

      currentGroupMember = list;
    } else {
      currentGroupMember = [];
    }
    setState(() {
      searchMemberList = isSearchTextExist(searchText)
          ? currentGroupMember
          : null;
    });
  }

  handleRole(groupMemberList) {
    return groupMemberList
            ?.where((value) => value?.role == GroupMemberRoleType.member.value)
            .toList() ??
        [];
  }

  void submitDelete() async {
    if (selectedGroupMember.isNotEmpty) {
      final userIDs = selectedGroupMember.map((e) => e.userID).toList();
      widget.model.kickOffMember(userIDs);
      widget.onClose ?? Navigator.pop(context);
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    return UikitScreenUtils.getDeviceWidget(
      context: context,
      desktopWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GroupProfileMemberList(
          memberList: handleRole(
            searchMemberList ?? widget.model.groupMemberList,
          ),
          canSelectMember: true,
          canSlideDelete: false,
          onSelectedMemberChange: (selectedMember) {
            selectedGroupMember = selectedMember;
          },
          touchBottomCallBack: () {},
        ),
      ),
      defaultWidget: Scaffold(
        appBar: AppBar(
          title: Text(
            TIM_t("删除群成员"),
            style: TextStyle(color: theme.appbarTextColor, fontSize: 17),
          ),
          actions: [
            TextButton(
              onPressed: submitDelete,
              child: Text(
                TIM_t("确定"),
                style: TextStyle(color: theme.appbarTextColor, fontSize: 16),
              ),
            ),
          ],
          shadowColor: theme.weakBackgroundColor,
          backgroundColor: theme.appbarBgColor ?? theme.primaryColor,
          iconTheme: IconThemeData(color: theme.appbarTextColor),
        ),
        body: GroupProfileMemberList(
          memberList: handleRole(
            searchMemberList ?? widget.model.groupMemberList,
          ),
          canSelectMember: true,
          canSlideDelete: false,
          onSelectedMemberChange: (selectedMember) {
            selectedGroupMember = selectedMember;
          },
          touchBottomCallBack: () {},
        ),
      ),
    );
  }
}
