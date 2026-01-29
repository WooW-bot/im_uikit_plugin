import 'package:flutter/cupertino.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/group_profile_life_cycle.dart';
import 'package:im_uikit_plugin/data_services/conversation/conversation_services.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/friendship/friendship_services.dart';
import 'package:im_uikit_plugin/data_services/group/group_services.dart';
import 'package:im_uikit_plugin/data_services/message/message_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';

class UiGroupProfileModel extends ChangeNotifier {
  final CoreServicesImpl _coreServices = serviceLocator<CoreServicesImpl>();
  final GroupServices _groupServices = serviceLocator<GroupServices>();
  final ConversationService _conversationService =
      serviceLocator<ConversationService>();
  final MessageService _messageService = serviceLocator<MessageService>();
  final FriendshipServices _friendshipServices =
      serviceLocator<FriendshipServices>();
  GroupProfileLifeCycle? _lifeCycle;

  ImConversation? _conversation;
  String _groupID = "";
  List<ImFriendInfo>? _contactList;
  List<ImGroupMemberFullInfo?>? _groupMemberList;
  String _groupMemberListSeq = "0";
  ImGroupInfo? _groupInfo;
  Function(
    ImGroupMemberFullInfo groupMemberFullInfo,
    TapDownDetails? tapDetails,
  )?
  onClickUser;

  GroupProfileLifeCycle? get lifeCycle => _lifeCycle;

  set lifeCycle(GroupProfileLifeCycle? value) {
    _lifeCycle = value;
  }

  ImConversation? get conversation => _conversation;

  set conversation(ImConversation? value) {
    _conversation = value;
  }

  String get groupID => _groupID;

  set groupID(String value) {
    _groupID = value;
  }

  List<ImFriendInfo> get contactList => _contactList ?? [];

  set contactList(List<ImFriendInfo> value) {
    _contactList = value;
  }

  List<ImGroupMemberFullInfo?> get groupMemberList => _groupMemberList ?? [];

  set groupMemberList(List<ImGroupMemberFullInfo?> value) {
    _groupMemberList = value;
  }

  ImGroupInfo? get groupInfo => _groupInfo;

  set groupInfo(ImGroupInfo? value) {
    _groupInfo = value;
  }

  void loadData(String groupID) {
    _groupID = groupID;
    loadGroupInfo(groupID);
    loadGroupMemberList(groupID: groupID);
    _loadConversation();
    _loadContactList();
  }

  loadGroupInfo(String groupID) async {
    final groupInfo = await _groupServices.getGroupsInfo(
      groupIDList: [groupID],
    );
    if (groupInfo != null) {
      final groupRes = groupInfo.first;
      if (groupRes.resultCode == 0) {
        _groupInfo = groupRes.groupInfo;
      }
    }
    notifyListeners();
  }

  Future<void> loadGroupMemberList({
    required String groupID,
    int count = 100,
    String? seq,
  }) async {
    final String? nextSeq = await _loadGroupMemberListFunction(
      groupID: groupID,
      seq: seq,
      count: count,
    );
    if (nextSeq != null && nextSeq != "0" && nextSeq != "") {
      return await loadGroupMemberList(
        groupID: groupID,
        count: count,
        seq: nextSeq,
      );
    } else {
      notifyListeners();
    }
  }

  Future<String?> _loadGroupMemberListFunction({
    required String groupID,
    int count = 100,
    String? seq,
  }) async {
    if (seq == null || seq == "" || seq == "0") {
      _groupMemberList?.clear();
    }
    final res = await _groupServices.getGroupMemberList(
      groupID: groupID,
      filter: GroupMemberFilterTypeEnum.IM_GROUP_MEMBER_FILTER_ALL,
      count: count,
      nextSeq: seq ?? _groupMemberListSeq,
    );
    final groupMemberListRes = res.data;
    if (res.code == 0 && groupMemberListRes != null) {
      final groupMemberListTemp = groupMemberListRes.memberInfoList ?? [];
      // TODO
      Logger.info(
        "loadGroupMemberListfinish,groupMemberListTemp, ${groupMemberListRes.nextSeq},  ${groupMemberListTemp.length}",
      );
      _groupMemberList = [...?_groupMemberList, ...groupMemberListTemp];
      _groupMemberListSeq = groupMemberListRes.nextSeq ?? "0";
    }
    return groupMemberListRes?.nextSeq;
  }

  Future<void> processGroupMemberListEnter({
    required String groupID,
    required List<ImGroupMemberInfo> memberList,
  }) async {
    final List<ImGroupMemberFullInfo> fullInfoList = memberList
        .where((member) => member.userID != null)
        .map((member) {
          return ImGroupMemberFullInfo(
            userID: member.userID!,
            nickName: member.nickName,
            nameCard: member.nameCard,
            friendRemark: member.friendRemark,
            faceUrl: member.faceUrl,
            onlineDevices: member.onlineDevices,
          );
        })
        .toList();

    for (final fullInfo in fullInfoList) {
      final exists =
          _groupMemberList?.any((e) => e?.userID == fullInfo.userID) ?? false;
      if (!exists) {
        _groupMemberList = [...?_groupMemberList, fullInfo];
      }
    }
  }

  Future<void> processGroupMemberListLeave({
    required String groupID,
    required List<ImGroupMemberInfo> memberList,
  }) async {
    final Set<String?> userIDsToRemove = memberList
        .map((member) => member.userID)
        .toSet();

    _groupMemberList?.removeWhere(
      (member) => userIDsToRemove.contains(member?.userID),
    );
  }

  _loadConversation() async {
    conversation = await _conversationService.getConversation(
      conversationID: "group_$_groupID",
    );
  }

  _loadContactList() async {
    final res = await _friendshipServices.getFriendList();
    _contactList = res;
  }

  pinedConversation(bool isPined) async {
    await _conversationService.pinConversation(
      conversationID: "group_$_groupID",
      isPinned: isPined,
    );
    conversation?.isPinned = isPined;
    notifyListeners();
  }

  setMessageDisturb(bool value) async {
    final res = await _messageService.setGroupReceiveMessageOpt(
      groupID: _groupID,
      opt: value
          ? ReceiveMsgOptEnum.IM_RECEIVE_NOT_NOTIFY_MESSAGE
          : ReceiveMsgOptEnum.IM_RECEIVE_MESSAGE,
    );
    if (res.code == 0) {
      conversation?.recvOpt =
          (value
                  ? ReceiveMsgOptEnum.IM_RECEIVE_NOT_NOTIFY_MESSAGE
                  : ReceiveMsgOptEnum.IM_RECEIVE_MESSAGE)
              .index;
    }
    notifyListeners();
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

  Future<ImCallback?> setGroupName(String groupName) async {
    if (_groupInfo != null) {
      String? originalGroupName = _groupInfo?.groupName;
      _groupInfo?.groupName = groupName;
      ImGroupInfo imGroupInfo = ImGroupInfo(
        groupID: _groupID,
        groupType: _groupInfo!.groupType,
      );
      imGroupInfo.groupName = groupName;
      final response = await _groupServices.setGroupInfo(info: imGroupInfo);
      if (response.code != 0) {
        _groupInfo?.groupName = originalGroupName;
      }
      notifyListeners();
      return response;
    }
    return null;
  }

  setGroupNotification(String notification) async {
    if (_groupInfo != null) {
      ImGroupInfo imGroupInfo = ImGroupInfo(
        groupID: _groupID,
        groupType: _groupInfo!.groupType,
      );
      imGroupInfo.notification = notification;
      final response = await _groupServices.setGroupInfo(info: imGroupInfo);
      if (response.code == 0) {
        notifyListeners();
        _groupInfo?.notification = notification;
      }
    }
  }

  String getSelfNameCard() {
    try {
      final loginUserID = _coreServices.loginUserInfo?.userId;
      String nameCard = "";
      if (_groupMemberList != null) {
        nameCard =
            groupMemberList
                .firstWhere((element) => element?.userID == loginUserID)
                ?.nameCard ??
            "";
      }

      return nameCard;
    } catch (err) {
      return "";
    }
  }

  Future<ImCallback?> setNameCard(String nameCard) async {
    final loginUserID = _coreServices.loginUserInfo?.userId;
    if (loginUserID != null) {
      final res = await _groupServices.setGroupMemberInfo(
        groupID: _groupID,
        userID: loginUserID,
        nameCard: nameCard,
      );
      if (res.code == 0) {
        final targetIndex = _groupMemberList?.indexWhere(
          (element) => element?.userID == loginUserID,
        );
        if (targetIndex != -1) {
          _groupMemberList![targetIndex!]!.nameCard = nameCard;
          notifyListeners();
        }
      }
      return res;
    }
    return null;
  }

  Future<ImCallback?> setGroupAddOpt(int addOpt) async {
    if (_groupInfo != null) {
      int? originalAddopt = _groupInfo?.groupAddOpt;
      _groupInfo?.groupAddOpt = addOpt;
      ImGroupInfo imGroupInfo = ImGroupInfo(
        groupID: _groupID,
        groupType: _groupInfo!.groupType,
      );
      imGroupInfo.groupAddOpt = addOpt;
      final response = await _groupServices.setGroupInfo(info: imGroupInfo);
      if (response.code != 0) {
        _groupInfo?.groupAddOpt = originalAddopt;
      }
      notifyListeners();
      return response;
    }
    return null;
  }

  Future<ImCallback> setMemberToNormal(String userID) async {
    final res = await _groupServices.setGroupMemberRole(
      groupID: _groupID,
      userID: userID,
      role: GroupMemberRoleType.member,
    );
    if (res.code == 0) {
      final targetIndex = _groupMemberList!.indexWhere(
        (e) => e!.userID == userID,
      );
      if (targetIndex != -1) {
        final targetElem = _groupMemberList![targetIndex];
        targetElem?.role = GroupMemberRoleType.member.value;
        _groupMemberList![targetIndex] = targetElem;
      }
      notifyListeners();
    }
    return res;
  }

  Future<ImCallback> setMemberToAdmin(String userID) async {
    final res = await _groupServices.setGroupMemberRole(
      groupID: _groupID,
      userID: userID,
      role: GroupMemberRoleType.admin,
    );
    if (res.code == 0) {
      final targetIndex = _groupMemberList!.indexWhere(
        (e) => e!.userID == userID,
      );
      if (targetIndex != -1) {
        final targetElem = _groupMemberList![targetIndex];
        targetElem?.role = GroupMemberRoleType.admin.value;
        _groupMemberList![targetIndex] = targetElem;
      }
      notifyListeners();
    }
    return res;
  }

  void onOwnerChanged(String? userID) {
    if (userID == null) {
      return;
    }

    // 把之前的群主更新为普通成员
    final preOwnerIndex = _groupMemberList!.indexWhere(
      (e) => e!.role == GroupMemberRoleType.owner,
    );
    if (preOwnerIndex != -1) {
      final preOwnerElem = _groupMemberList![preOwnerIndex];
      preOwnerElem?.role = GroupMemberRoleType.owner.value;

      print("preOwnerUserID: ${preOwnerElem?.userID}");
    }

    // 设置新的群主
    final targetIndex = _groupMemberList!.indexWhere(
      (e) => e!.userID == userID,
    );
    if (targetIndex != -1) {
      final targetElem = _groupMemberList![targetIndex];
      targetElem?.role = GroupMemberRoleType.owner.value;
      _groupMemberList![targetIndex] = targetElem;

      print("newOwnerUserID: ${targetElem?.userID}");
    }

    notifyListeners();
  }

  bool canInviteMember() {
    final groupType = _groupInfo?.groupType;
    return groupType == GroupType.work || groupType == "Private";
  }

  bool canKickOffMember() {
    final isGroupOwner = _groupInfo?.role == GroupMemberRoleType.owner;
    final isAdmin = _groupInfo?.role == GroupMemberRoleType.admin;
    if (_groupInfo?.groupType == GroupType.work) {
      /// work 群主才能踢人
      return isGroupOwner;
    }

    if (_groupInfo?.groupType == GroupType.public ||
        _groupInfo?.groupType == GroupType.meeting) {
      /// public || meeting 群主和管理员可以踢人
      return isGroupOwner || isAdmin;
    }

    return false;
  }

  Future<ImCallback?> setMuteAll(bool muteAll) async {
    if (_groupInfo != null) {
      _groupInfo?.isAllMuted = muteAll;
      ImGroupInfo imGroupInfo = ImGroupInfo(
        groupID: _groupID,
        groupType: _groupInfo!.groupType,
      );
      imGroupInfo.isAllMuted = muteAll;
      final response = await _groupServices.setGroupInfo(info: imGroupInfo);
      if (response.code != 0) {
        _groupInfo?.isAllMuted = muteAll;
      }
      notifyListeners();
      return response;
    }
    return null;
  }

  Future<ImCallback?> muteGroupMember(
    String userID,
    bool isMute,
    int? serverTime,
  ) async {
    const muteTime = 315360000;
    final res = await _groupServices.muteGroupMember(
      groupID: _groupID,
      userID: userID,
      seconds: isMute ? muteTime : 0,
    );
    if (res.code == 0) {
      final targetIndex = _groupMemberList!.indexWhere(
        (e) => e!.userID == userID,
      );
      if (targetIndex != -1) {
        final targetElem = _groupMemberList![targetIndex];
        targetElem?.muteUntil = isMute ? (serverTime ?? 0) + muteTime : 0;
        _groupMemberList![targetIndex] = targetElem;
      }
      notifyListeners();
    }
    return null;
  }

  Future<ImCallback> kickOffMember(List<String> userIDs) async {
    final res = await _groupServices.kickGroupMember(
      groupID: _groupID,
      memberList: userIDs,
    );
    return res;
  }

  Future<ImValueCallback<List<ImGroupMemberOperationResult>>> inviteUserToGroup(
    List<String> userIDS,
  ) async {
    final res = await _groupServices.inviteUserToGroup(
      groupID: _groupID,
      userList: userIDS,
    );
    return res;
  }
}
