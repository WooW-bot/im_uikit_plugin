import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/group/group_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_ui_group_member_search.dart';
import 'package:im_uikit_plugin/ui/widgets/group_member_list.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class SelectCallInviter extends StatefulWidget {
  final String? groupID;

  const SelectCallInviter({this.groupID, super.key});

  @override
  State<StatefulWidget> createState() => _SelectCallInviterState();
}

class _SelectCallInviterState extends ImUikitState<SelectCallInviter> {
  final CoreServicesImpl _coreServicesImpl = serviceLocator<CoreServicesImpl>();
  final GroupServices _groupServices = serviceLocator<GroupServices>();
  List<ImGroupMemberFullInfo> selectedMember = [];
  List<ImGroupMemberFullInfo?>? _groupMemberList = [];
  String _groupMemberListSeq = "0";
  List<ImGroupMemberFullInfo?>? searchMemberList;
  String? searchText;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.groupID != null) {
      _loadGroupMemberList(groupID: widget.groupID!);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  bool isSearchTextExist(String? searchText) {
    return searchText != null && searchText != "";
  }

  Future<void> _loadGroupMemberList({
    required String groupID,
    int count = 100,
    String? seq,
  }) async {
    if (seq == null || seq == "" || seq == "0") {
      _groupMemberList = [];
    }
    final String? nextSeq = await _loadGroupMemberListFunction(
      groupID: groupID,
      seq: seq,
      count: count,
    );
    if (nextSeq != null && nextSeq != "0" && nextSeq != "") {
      return await _loadGroupMemberList(
        groupID: groupID,
        count: count,
        seq: nextSeq,
      );
    } else {
      setState(() {
        _groupMemberList = _groupMemberList;
        searchMemberList = _groupMemberList;
        loading = true;
      });
    }
  }

  Future<String?> _loadGroupMemberListFunction({
    required String groupID,
    int count = 100,
    String? seq,
  }) async {
    if (seq == "0") {
      _groupMemberList?.clear();
    }
    final res = await _groupServices.getGroupMemberList(
      groupID: widget.groupID!,
      filter: GroupMemberFilterTypeEnum.IM_GROUP_MEMBER_FILTER_ALL,
      count: count,
      nextSeq: seq ?? _groupMemberListSeq,
    );
    final groupMemberListRes = res.data;
    if (res.code == 0 && groupMemberListRes != null) {
      final groupMemberListTemp = groupMemberListRes.memberInfoList ?? [];
      _groupMemberList = [...?_groupMemberList, ...groupMemberListTemp];
      _groupMemberListSeq = groupMemberListRes.nextSeq ?? "0";
    }
    return groupMemberListRes?.nextSeq;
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
    loading = true;
    if (widget.groupID == null || widget.groupID!.isEmpty) {
      return;
    }
    List<ImGroupMemberFullInfo?> currentGroupMember = [];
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

      currentGroupMember = list;
    } else {
      currentGroupMember = [];
    }
    setState(() {
      loading = false;
      searchMemberList = isSearchTextExist(searchText)
          ? currentGroupMember
          : _groupMemberList;
    });
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    return Scaffold(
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
            style: TextStyle(color: theme.appbarTextColor, fontSize: 14),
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
              style: TextStyle(color: theme.appbarTextColor, fontSize: 14),
            ),
          ),
        ],
        centerTitle: true,
        leadingWidth: 80,
        title: Text(
          TIM_t("发起呼叫"),
          style: TextStyle(color: theme.appbarTextColor, fontSize: 17),
        ),
      ),
      body: ((searchMemberList ?? []).isNotEmpty || loading == false)
          ? GroupProfileMemberList(
              customTopArea: PlatformUtils().isWeb
                  ? null
                  : GroupMemberSearchTextField(
                      onTextChange: (text) =>
                          handleSearchGroupMembers(text, context),
                    ),
              memberList: (searchMemberList ?? [])
                  .where(
                    (element) =>
                        element?.userID != _coreServicesImpl.loginInfo.userID,
                  )
                  .toList(),
              canSlideDelete: false,
              canSelectMember: true,
              onSelectedMemberChange: (member) {
                selectedMember = member;
                setState(() {});
              },
            )
          : Center(
              child: LoadingAnimationWidget.staggeredDotsWave(
                color: theme.primaryColor ?? Colors.grey,
                size: 40,
              ),
            ),
    );
  }
}
