import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_friendship_listener.dart';
import 'package:im_sdk_plugin/models/im_user_status.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/block_list_life_cycle.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/friend_list_life_cycle.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/new_contact_life_cycle.dart';
import 'package:im_uikit_plugin/data_services/friendship/friendship_services.dart';
import 'package:im_uikit_plugin/data_services/group/group_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';

import 'ui_self_info_view_model.dart';

class UiFriendshipViewModel extends ChangeNotifier {
  final FriendshipServices _friendshipServices =
      serviceLocator<FriendshipServices>();
  final GroupServices _groupServices = serviceLocator<GroupServices>();
  final UiSelfInfoViewModel selfInfoViewModel =
      serviceLocator<UiSelfInfoViewModel>();
  late ImFriendshipListener friendShipListener;
  List<ImFriendApplication?>? _friendApplicationList;
  List<ImFriendInfo>? _friendList;
  List<ImGroupInfo>? _groupList;
  List<ImUserStatus>? _userStatusList;
  int _friendApplicationAmount = 0;
  List<ImFriendInfo>? _blockList;
  NewContactLifeCycle? _newContactLifeCycle;
  FriendListLifeCycle? _contactListLifeCycle;
  BlockListLifeCycle? _blockListLifeCycle;

  set newContactLifeCycle(NewContactLifeCycle? value) {
    _newContactLifeCycle = value;
  }

  set contactListLifeCycle(FriendListLifeCycle? value) {
    _contactListLifeCycle = value;
  }

  set blockListLifeCycle(BlockListLifeCycle? value) {
    _blockListLifeCycle = value;
  }

  set userStatusList(List<ImUserStatus> value) {
    _userStatusList = value;
    notifyListeners();
  }

  List<ImUserStatus> get userStatusList => _userStatusList ?? [];

  List<ImFriendInfo> get blockList {
    return _blockList ?? [];
  }

  List<ImGroupInfo> get groupList {
    return _groupList ?? [];
  }

  List<ImFriendInfo>? get friendList {
    return _friendList;
  }

  int get friendApplicationAmount => _friendApplicationAmount;

  List<ImFriendApplication?>? get friendApplicationList =>
      _friendApplicationList;

  UiFriendshipViewModel() {
    friendShipListener = ImFriendshipListener(
      onFriendApplicationListAdded: (applicationList) {
        loadContactApplicationData();
      },
      onFriendApplicationListDeleted: (userIDList) {
        loadContactApplicationData();
      },
      onFriendApplicationListRead: () {
        loadContactApplicationData();
      },
      onFriendInfoChanged: (infoList) {
        loadContactListData();
      },
      onFriendListAdded: (users) async {
        await loadContactListData();
        loadUserStatus();
      },
      onFriendListDeleted: (userList) async {
        await loadContactListData();
        loadUserStatus();
      },
      onBlackListAdd: (infoList) async {
        await loadBlockListData();
        loadUserStatus();
      },
      onBlackListDeleted: (userList) async {
        await loadBlockListData();
        loadUserStatus();
      },
    );
  }

  initFriendShipModel() {
    loadData();
  }

  loadData() async {
    loadContactApplicationData();
    loadBlockListData();
    await loadContactListData();
    loadUserStatus();
  }

  clearData() {
    _friendApplicationList = [];
    _friendApplicationAmount = 0;
    _friendList = [];
    _userStatusList = [];
    _blockList = [];
    notifyListeners();
  }

  loadUserStatus() async {
    if (selfInfoViewModel.globalConfig?.isShowOnlineStatus == false ||
        friendList == null ||
        friendList!.isEmpty) {
      return;
    }

    final List<List<String>> userIDSet = [];
    final int needHowManyRequest = ((friendList!.length) / 500).ceil();
    final int amountEachRequest = ((friendList!.length) / needHowManyRequest)
        .ceil();

    for (int i = 0; i < needHowManyRequest; i++) {
      userIDSet.add(
        friendList!
            .getRange(
              i * amountEachRequest,
              min(friendList!.length, (i + 1) * amountEachRequest),
            )
            .map((e) => e.toId)
            .toList(),
      );
    }

    final List<List<ImUserStatus>> userStatus = await Future.wait([
      ...userIDSet.map((userIDList) async {
        return await _friendshipServices.getUserStatus(userIDList: userIDList);
      }),
    ]);

    final List<ImUserStatus> flatUserStatus = [];
    for (var e in userStatus) {
      flatUserStatus.addAll(e);
    }
    userStatusList = flatUserStatus;
  }

  loadContactApplicationData() async {
    final newContactRes = await _friendshipServices.getFriendApplicationList();
    // Only Received Application
    _friendApplicationList = newContactRes?.friendApplicationList
        ?.where(
          (item) =>
              item!.type ==
              FriendApplicationTypeEnum.IM_FRIEND_APPLICATION_COME_IN.index,
        )
        .toList();
    _friendApplicationAmount = _friendApplicationList?.length ?? 0;
    notifyListeners();
  }

  Future<void> loadContactListData() async {
    final List<ImFriendInfo> res =
        await _friendshipServices.getFriendList() ?? [];
    final memberList =
        await _contactListLifeCycle?.friendListWillMount(res) ?? res;
    _friendList = memberList;
    notifyListeners();
    return;
  }

  Future<bool> isFriend(String userID) async {
    final List<ImFriendInfo> res =
        await _friendshipServices.getFriendList() ?? [];
    for (ImFriendInfo info in res) {
      if (info.toId == userID) {
        return true;
      }
    }

    return false;
  }

  Future<void> loadBlockListData() async {
    final blockListRes = await _friendshipServices.getBlackList();
    _blockList = blockListRes ?? [];
    notifyListeners();
    return;
  }

  loadGroupListData() async {
    final groupListRes = await _groupServices.getJoinedGroupList();
    _groupList = groupListRes ?? [];
    if (_groupList != null && _groupList!.isNotEmpty) {
      notifyListeners();
    }
    return;
  }

  Future<List<ImFriendOperationResult>?> deleteFromBlockList(
    List<String> userIDList,
  ) async {
    if (_blockListLifeCycle?.shouldDeleteFromBlockList != null &&
        await _blockListLifeCycle!.shouldDeleteFromBlockList(userIDList) ==
            false) {
      return null;
    }
    final res = await _friendshipServices.deleteFromBlackList(
      userIDList: userIDList,
    );
    if (res != null) {
      return res;
    }
    return null;
  }

  Future<ImFriendOperationResult?> acceptFriendApplication(
    String userID,
    int type,
  ) async {
    if (_newContactLifeCycle?.shouldAcceptContactApplication != null &&
        await _newContactLifeCycle!.shouldAcceptContactApplication(userID) ==
            false) {
      return null;
    }
    final res = await _friendshipServices.acceptFriendApplication(
      responseType: FriendResponseTypeEnum.IM_FRIEND_ACCEPT_AGREE_AND_ADD,
      type: FriendApplicationTypeEnum.values[type],
      userID: userID,
    );
    if (res != null) {
      return res;
    }
    return null;
  }

  Future<ImFriendOperationResult?> refuseFriendApplication(
    String userID,
    int type,
  ) async {
    if (_newContactLifeCycle?.shouldRefuseContactApplication != null &&
        await _newContactLifeCycle!.shouldRefuseContactApplication(userID) ==
            false) {
      return null;
    }
    final res = await _friendshipServices.refuseFriendApplication(
      type: FriendApplicationTypeEnum.values[type],
      userID: userID,
    );
    if (res != null) {
      return res;
    }
    return null;
  }

  Future<List<ImGroupMemberFullInfo?>> getGroupMembersInfo({
    required String groupID,
    required List<String> memberList,
  }) async {
    final res = await _groupServices.getGroupMembersInfo(
      groupID: groupID,
      memberList: memberList,
    );
    return res.data ?? [];
  }

  setFriendListener({ImFriendshipListener? listener}) {
    _friendshipServices.setFriendListener(friendShipListener);
  }

  removeFriendshipListener({ImFriendshipListener? listener}) {
    _friendshipServices.setFriendListener(null);
  }
}
