import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:im_sdk_plugin/listener/im_group_listener.dart';
import 'package:im_sdk_plugin/manager/im_manager.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/group/group_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/im_uikit_plugin.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

enum UpdateType {
  groupInfo,
  memberEnter,
  memberLeave,
  joinApplicationList,
  groupDismissed,
  kickedFromGroup,
}

class NeedUpdate {
  final String groupID;
  final UpdateType updateType;
  final dynamic extraData;
  int? groupInfoSubType;
  String? ownerID;

  NeedUpdate(this.groupID, this.updateType, this.extraData);
}

class UiGroupListenerModel extends ChangeNotifier {
  final GroupServices _groupServices = serviceLocator<GroupServices>();
  ImGroupListener? _groupListener;
  NeedUpdate? _needUpdate;
  final UiChatGlobalModel chatViewModel = serviceLocator<UiChatGlobalModel>();
  late CoreServicesImpl coreInstance = IMUIKitCore.getInstance();
  late IMManager sdkInstance = IMUIKitCore.getSDKInstance();

  NeedUpdate? get needUpdate => _needUpdate;

  set needUpdate(NeedUpdate? value) {
    Future.delayed(const Duration(seconds: 0), () {
      _needUpdate = value;
    });
  }

  UiGroupListenerModel() {
    _groupListener = ImGroupListener(
      onMemberInvited: (groupID, opUser, memberList) {
        _needUpdate = NeedUpdate(groupID, UpdateType.memberEnter, memberList);
        notifyListeners();
      },
      onMemberKicked: (groupID, opUser, memberList) async {
        if (_isLoginUserKickedFromGroup(groupID, memberList)) {
          _deleteGroupConversation(groupID);

          final groupName = await _getGroupName(groupID);
          _needUpdate = NeedUpdate(
            groupID,
            UpdateType.kickedFromGroup,
            groupName,
          );
          notifyListeners();
        }
      },
      onMemberEnter: (String groupID, List<ImGroupMemberInfo> memberList) {
        _needUpdate = NeedUpdate(groupID, UpdateType.memberEnter, memberList);
        notifyListeners();
      },
      onMemberLeave: (String groupID, ImGroupMemberInfo member) {
        _needUpdate = NeedUpdate(groupID, UpdateType.memberLeave, [member]);
        notifyListeners();
      },
      onGroupInfoChanged: (groupID, changeInfos) {
        _needUpdate = NeedUpdate(groupID, UpdateType.groupInfo, "");
        for (ImGroupChangeInfo info in changeInfos) {
          if (info.type == GroupChangeInfoType.owner.value) {
            _needUpdate!.groupInfoSubType = GroupChangeInfoType.owner.value;
            _needUpdate!.ownerID = info.value;
          }
        }
        notifyListeners();
      },
      onReceiveJoinApplication:
          (String groupID, ImGroupMemberInfo member, String opReason) async {
            _onReceiveJoinApplication(groupID, member, opReason);
            chatViewModel.refreshGroupApplicationList();
            notifyListeners();
          },
      onGroupDismissed: (String groupID, ImGroupMemberInfo opUser) async {
        _deleteGroupConversation(groupID);
        final groupName = await _getGroupName(groupID);
        _needUpdate = NeedUpdate(groupID, UpdateType.groupDismissed, groupName);
        notifyListeners();
      },
    );
  }

  setGroupListener() {
    _groupServices.setGroupListener(_groupListener!);
  }

  removeGroupListener() {
    _groupServices.setGroupListener(null);
  }

  getCommunityCategoryList(String groupID) async {
    final Map<String, String>? customInfo = await getCommunityCustomInfo(
      groupID,
    );
    if (customInfo != null) {
      final String? categoryListString = customInfo["categoryList"];
      if (categoryListString != null && categoryListString.isNotEmpty) {
        return jsonDecode(categoryListString);
      }
    }
  }

  Future<Map<String, String>?> getCommunityCustomInfo(String groupID) async {
    ImValueCallback<List<ImGroupInfoResult>> res = await ImSDKPlugin.imManager
        .getGroupManager()
        .getGroupsInfo(groupIDList: [groupID]);
    if (res.code != 0) {
      final ImGroupInfoResult? groupInfo = res.data?[0];
      if (groupInfo != null) {
        Map<String, String>? customInfo = groupInfo.groupInfo?.customInfo;
        return customInfo;
      }
    }
    return null;
  }

  setCommunityCategoryList(
    String groupID,
    String groupType,
    List<String> newCategoryList,
  ) async {
    final Map<String, String>? customInfo = await getCommunityCustomInfo(
      groupID,
    );
    customInfo?["categoryList"] = jsonEncode(newCategoryList);
    ImSDKPlugin.imManager.getGroupManager().setGroupInfo(
      info: ImGroupInfo(
        customInfo: customInfo,
        groupID: groupID,
        groupType: groupType,
        // ...其他资料
      ),
    );
  }

  addCategoryForTopic(String groupID, String categoryName) {
    ImSDKPlugin.imManager.getGroupManager().setTopicInfo(
      topicInfo: ImTopicInfo(customString: categoryName),
      groupID: groupID,
    );
  }

  _onReceiveJoinApplication(
    String groupID,
    ImGroupMemberInfo member,
    String opReason,
  ) {
    Future.delayed(
      const Duration(milliseconds: 500),
      () => chatViewModel.refreshGroupApplicationList(),
    );
  }

  Future<String> _getGroupName(String groupID) async {
    final groupInfoList = await sdkInstance.getGroupManager().getGroupsInfo(
      groupIDList: [groupID],
    );
    String groupName = TIM_t("群组");
    if (groupInfoList.data != null) {
      groupName = groupInfoList.data!.first.groupInfo!.groupName!;
    }
    return groupName;
  }

  void _deleteGroupConversation(String groupID) async {
    sdkInstance.getConversationManager().deleteConversation(
      conversationID: "group_$groupID",
    );
  }

  bool _isLoginUserKickedFromGroup(
    String groupID,
    List<ImGroupMemberInfo> memberList,
  ) {
    final loginUserInfo = coreInstance.loginInfo;
    int index = memberList.indexWhere(
      (element) => element.userID == loginUserInfo.userID,
    );
    if (index > -1) {
      return true;
    }
    return false;
  }
}
