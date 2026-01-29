import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_self_info_view_model.dart';
import 'package:im_uikit_plugin/data_services/group/group_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_ui_group_member_search.dart';
import 'package:im_uikit_plugin/ui/widgets/group_member_list.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class AtText extends StatefulWidget {
  final String? groupID;
  final ImGroupInfo? groupInfo;
  final List<ImGroupMemberFullInfo?>? groupMemberList;
  final VoidCallback? closeFunc;
  final Function(List<ImGroupMemberFullInfo> memberInfo)? onChooseMember;
  final bool canAtAll;

  // some Group type cant @all
  final String? groupType;

  const AtText({
    this.groupID,
    this.groupType,
    super.key,
    this.groupInfo,
    this.groupMemberList,
    this.closeFunc,
    this.onChooseMember,
    this.canAtAll = false,
  });

  @override
  State<StatefulWidget> createState() => _AtTextState();
}

class _AtTextState extends ImUikitState<AtText> {
  final GroupServices _groupServices = serviceLocator<GroupServices>();
  final UiSelfInfoViewModel _selfInfoViewModel =
      serviceLocator<UiSelfInfoViewModel>();

  List<ImGroupMemberFullInfo?>? groupMemberList;
  List<ImGroupMemberFullInfo?>? searchMemberList;

  List<ImGroupMemberFullInfo> selectedGroupMemberList = [];

  @override
  void initState() {
    groupMemberList = widget.groupMemberList;
    searchMemberList = groupMemberList;
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _submitAtMemberList() {
    if (widget.closeFunc != null) {
      widget.closeFunc!();
    }

    if (widget.onChooseMember != null) {
      widget.onChooseMember!(selectedGroupMemberList);
    } else {
      Navigator.pop(context, selectedGroupMemberList);
    }
  }

  Future<ImValueCallback<GroupMemberInfoSearchResult>> searchGroupMember(
    ImGroupMemberSearchParam searchParam,
  ) async {
    final res = await _groupServices.searchGroupMembers(
      searchParam: searchParam,
    );

    if (res.code == 0) {}
    return res;
  }

  handleSearchGroupMembers(String searchText, context) async {
    final res = await searchGroupMember(
      ImGroupMemberSearchParam(
        keywordList: [searchText],
        groupIDList: [widget.groupID!],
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
      searchMemberList = list;
    }

    setState(() {
      searchMemberList = isSearchTextExist(searchText)
          ? searchMemberList
          : groupMemberList;
    });
  }

  bool isSearchTextExist(String? searchText) {
    return searchText != null && searchText != "";
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    ImUserFullInfo? loginUserInfo = _selfInfoViewModel.loginInfo;
    if (loginUserInfo != null) {
      searchMemberList?.removeWhere((memberInfo) {
        return memberInfo?.userID == loginUserInfo.userId;
      });
    }

    Widget mentionedMembersBody() {
      return GroupProfileMemberList(
        groupType: widget.groupType ?? "",
        memberList: searchMemberList ?? [],
        canAtAll: widget.canAtAll,
        canSelectMember: true,
        canSlideDelete: false,
        onSelectedMemberChange: (selectedMemberList) {
          selectedGroupMemberList = selectedMemberList;
          bool isAtAllSelected = selectedGroupMemberList.where((element) {
            return element.userID == GroupProfileMemberList.AT_ALL_USER_ID;
          }).isNotEmpty;

          if (isAtAllSelected) {
            _submitAtMemberList();
          }
        },
        touchBottomCallBack: () {
          // Get all by once, unnecessary to load more
        },
        customTopArea: PlatformUtils().isWeb
            ? null
            : GroupMemberSearchTextField(
                onTextChange: (text) => handleSearchGroupMembers(text, context),
              ),
      );
    }

    return UikitScreenUtils.getDeviceWidget(
      context: context,
      desktopWidget: mentionedMembersBody(),
      defaultWidget: Scaffold(
        appBar: AppBar(
          shadowColor: theme.weakBackgroundColor,
          iconTheme: IconThemeData(color: theme.appbarTextColor),
          backgroundColor: theme.appbarBgColor ?? theme.primaryColor,
          leading: Row(
            children: [
              IconButton(
                padding: const EdgeInsets.only(left: 16),
                constraints: const BoxConstraints(),
                icon: Image.asset(
                  'images/arrow_back.png',
                  package: 'tencent_cloud_chat_uikit',
                  height: 34,
                  width: 34,
                  color: theme.appbarTextColor,
                ),
                onPressed: () async {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
          centerTitle: true,
          leadingWidth: 100,
          title: Text(
            TIM_t("选择提醒人"),
            style: TextStyle(color: theme.appbarTextColor, fontSize: 17),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _submitAtMemberList();
              },
              child: Text(
                TIM_t("确定"),
                style: TextStyle(color: theme.appbarTextColor, fontSize: 14),
              ),
            ),
          ],
        ),
        body: mentionedMembersBody(),
      ),
    );
  }
}
