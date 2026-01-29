import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_ui_group_member_search.dart';
import 'package:im_uikit_plugin/ui/widgets/group_member_list.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

GlobalKey<_SelectNewGroupOwner> selectNewGroupOwnerKey = GlobalKey();

class SelectNewGroupOwner extends StatefulWidget {
  final String? groupID;
  final UiGroupProfileModel model;
  final ValueChanged<List<ImGroupMemberFullInfo>>? onSelectedMember;

  const SelectNewGroupOwner({
    this.groupID,
    super.key,
    required this.model,
    this.onSelectedMember,
  });

  @override
  State<StatefulWidget> createState() => _SelectNewGroupOwner();
}

class _SelectNewGroupOwner extends ImUikitState<SelectNewGroupOwner> {
  final CoreServicesImpl _coreServicesImpl = serviceLocator<CoreServicesImpl>();
  List<ImGroupMemberFullInfo> selectedMember = [];
  List<ImGroupMemberFullInfo?>? searchMemberList;
  String? searchText;

  @override
  void dispose() {
    super.dispose();
  }

  bool isSearchTextExist(String? searchText) {
    return searchText != null && searchText != "";
  }

  handleSearchGroupMembers(String searchText, context) async {
    searchText = searchText;
    List<ImGroupMemberFullInfo?> currentGroupMember = widget
        .model
        .groupMemberList
        .where(
          (element) => element?.userID != _coreServicesImpl.loginInfo.userID,
        )
        .toList();
    final res = await widget.model.searchGroupMember(
      ImGroupMemberSearchParam(
        keywordList: [searchText],
        groupIDList: [widget.model.groupInfo!.groupID],
        isSearchMemberNameCard: true,
        isSearchMemberUserID: true,
        isSearchMemberNickName: true,
        isSearchMemberRemark: true,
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

  onSubmit() {
    if (widget.onSelectedMember != null) {
      widget.onSelectedMember!(selectedMember);
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    Widget memberBody() {
      return GroupProfileMemberList(
        customTopArea: PlatformUtils().isWeb
            ? null
            : GroupMemberSearchTextField(
                onTextChange: (text) => handleSearchGroupMembers(text, context),
              ),
        memberList: (searchMemberList ?? widget.model.groupMemberList)
            .where(
              (element) =>
                  element?.userID != _coreServicesImpl.loginInfo.userID,
            )
            .toList(),
        canSlideDelete: false,
        canSelectMember: true,
        maxSelectNum: 1,
        onSelectedMemberChange: (member) {
          selectedMember = member;
          setState(() {});
        },
        touchBottomCallBack: () {},
      );
    }

    return UikitScreenUtils.getDeviceWidget(
      context: context,
      defaultWidget: Scaffold(
        appBar: AppBar(
          shadowColor: theme.weakBackgroundColor,
          iconTheme: IconThemeData(color: theme.appbarTextColor),
          backgroundColor: theme.appbarBgColor ?? theme.primaryColor,
          leading: TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text(
              TIM_t("取消"),
              style: TextStyle(color: theme.appbarTextColor, fontSize: 16),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (selectedMember.isNotEmpty) {
                  Navigator.pop(context, selectedMember);
                }
              },
              child: Text(
                TIM_t("完成"),
                style: TextStyle(color: theme.appbarTextColor, fontSize: 16),
              ),
            ),
          ],
          centerTitle: true,
          leadingWidth: 100,
          title: Text(
            "转让群主",
            style: TextStyle(color: theme.appbarTextColor, fontSize: 16),
          ),
        ),
        body: memberBody(),
      ),
      desktopWidget: memberBody(),
    );
  }
}
