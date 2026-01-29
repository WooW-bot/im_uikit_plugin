import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_group_listener.dart';

abstract class GroupServices {
  Future<List<ImGroupInfo>?> getJoinedGroupList();

  Future<List<ImGroupInfoResult>?> getGroupsInfo({
    required List<String> groupIDList,
  });

  Future<ImValueCallback<ImGroupMemberInfoResult>> getGroupMemberList({
    required String groupID,
    required GroupMemberFilterTypeEnum filter,
    required String nextSeq,
    int count = 15,
    int offset = 0,
  });

  Future<ImValueCallback<List<ImGroupMemberFullInfo>>> getGroupMembersInfo({
    required String groupID,
    required List<String> memberList,
  });

  Future<ImCallback> setGroupInfo({required ImGroupInfo info});

  Future<ImCallback> setGroupMemberRole({
    required String groupID,
    required String userID,
    required GroupMemberRoleType role,
  });

  getGroupMembersInfoThrottle({
    required String groupID,
    required List<String> memberList,
    Function? callBack,
  });

  Future<ImCallback> muteGroupMember({
    required String groupID,
    required String userID,
    required int seconds,
  });

  Future<ImCallback> setGroupMemberInfo({
    required String groupID,
    required String userID,
    String? nameCard,
    Map<String, String>? customInfo,
  });

  Future<ImCallback> kickGroupMember({
    required String groupID,
    required List<String> memberList,
    String? reason,
  });

  Future<ImValueCallback<List<ImGroupMemberOperationResult>>>
  inviteUserToGroup({required String groupID, required List<String> userList});

  Future<ImValueCallback<List<ImGroupInfo>>> searchGroups({
    required ImGroupSearchParam searchParam,
  });

  Future<ImValueCallback<GroupMemberInfoSearchResult>> searchGroupMembers({
    required ImGroupMemberSearchParam searchParam,
  });

  Future<ImCallback> joinGroup({
    required String groupID,
    required String message,
  });

  Future<void> setGroupListener(ImGroupListener? listener);

  Future<ImValueCallback<ImGroupApplicationResult>> getGroupApplicationList();

  Future<ImCallback> acceptGroupApplication({
    required String groupID,
    required String fromUser,
    required String toUser,
    required int addTime,
    required int type,
    String? reason,
  });

  Future<ImCallback> refuseGroupApplication({
    String? reason,
    required int addTime,
    required String groupID,
    required String fromUser,
    required String toUser,
    required GroupApplicationTypeEnum type,
  });
}
