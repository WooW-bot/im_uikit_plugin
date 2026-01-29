// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_ui_group_member_search.dart';
import 'package:im_uikit_plugin/ui/widgets/group_member_list.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class GroupProfileMemberListPage extends StatefulWidget {
  List<ImGroupMemberFullInfo?> memberList;
  UiGroupProfileModel model;

  GroupProfileMemberListPage({
    super.key,
    required this.memberList,
    required this.model,
  });

  @override
  State<StatefulWidget> createState() => GroupProfileMemberListPageState();
}

class GroupProfileMemberListPageState
    extends ImUikitState<GroupProfileMemberListPage> {
  List<ImGroupMemberFullInfo?>? searchMemberList;
  String? searchText;

  _kickedOffMember(String userID) async {
    widget.model.kickOffMember([userID]);
  }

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

    if (!isSearchTextExist(searchText)) {
      setState(() {
        searchMemberList = null;
      });
      return;
    }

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
      searchMemberList = currentGroupMember;
    });
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor() == DeviceType.Desktop;
    return MultiProvider(
      providers: [ChangeNotifierProvider.value(value: widget.model)],
      builder: (BuildContext context, Widget? w) {
        final UiGroupProfileModel groupProfileModel =
            Provider.of<UiGroupProfileModel>(context);
        String option1 =
            groupProfileModel.groupInfo?.memberCount.toString() ??
            widget.memberList.length.toString();
        if (isDesktopScreen) {
          return GroupProfileMemberList(
            customTopArea: PlatformUtils().isWeb
                ? null
                : GroupMemberSearchTextField(
                    onTextChange: (text) =>
                        handleSearchGroupMembers(text, context),
                  ),
            memberList: searchMemberList ?? groupProfileModel.groupMemberList,
            removeMember: _kickedOffMember,
            touchBottomCallBack: () {},
            onTapMemberItem: (memberInfo, details) {
              if (widget.model.onClickUser != null) {
                widget.model.onClickUser!(memberInfo, details);
              }
            },
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(
              TIM_t_para("群成员({{option1}}人)", "群成员($option1人)")(
                option1: option1,
              ),
              style: TextStyle(color: theme.appbarTextColor, fontSize: 17),
            ),
            shadowColor: theme.weakBackgroundColor,
            backgroundColor: theme.appbarBgColor ?? theme.primaryColor,
            iconTheme: IconThemeData(color: theme.appbarTextColor),
          ),
          body: GroupProfileMemberList(
            customTopArea: PlatformUtils().isWeb
                ? null
                : GroupMemberSearchTextField(
                    onTextChange: (text) =>
                        handleSearchGroupMembers(text, context),
                  ),
            memberList: searchMemberList ?? groupProfileModel.groupMemberList,
            removeMember: _kickedOffMember,
            touchBottomCallBack: () {},
            onTapMemberItem: (memberInfo, details) {
              if (widget.model.onClickUser != null) {
                widget.model.onClickUser!(memberInfo, details);
              }
            },
          ),
        );
      },
    );
  }
}
