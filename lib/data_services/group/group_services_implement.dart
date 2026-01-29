import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_group_listener.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/group/group_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/ui/utils/error_message_converter.dart';
import 'package:im_uikit_plugin/ui/utils/optimize_utils.dart';

class GroupServicesImpl extends GroupServices {
  static List<Function?> groupInfoCallBackList = [];
  final CoreServicesImpl _coreService = serviceLocator<CoreServicesImpl>();
  final throttleGetGroupInfo = OptimizeUtils.throttle((val) async {
    String groupID = val["groupID"];
    List<String> memberList = val["memberList"];
    final res = await ImSDKPlugin.imManager
        .getGroupManager()
        .getGroupMembersInfo(groupID: groupID, memberList: memberList);
    emitGroupCbList(res.data ?? []);
    clearGroupCbList();
  }, 1000);

  static emitGroupCbList(List<ImGroupMemberFullInfo?> list) {
    for (var cb in groupInfoCallBackList) {
      cb!(list);
    }
  }

  static clearGroupCbList() {
    groupInfoCallBackList = [];
  }

  @override
  Future<List<ImGroupInfo>?> getJoinedGroupList() async {
    final res = await ImSDKPlugin.imManager
        .getGroupManager()
        .getJoinedGroupList();
    if (res.code == 0) {
      return res.data;
    } else {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
        ),
      );
      return null;
    }
  }

  @override
  Future<List<ImGroupInfoResult>?> getGroupsInfo({
    required List<String> groupIDList,
  }) async {
    final res = await ImSDKPlugin.imManager.getGroupManager().getGroupsInfo(
      groupIDList: groupIDList,
    );
    if (res.code == 0) {
      return res.data;
    } else {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
        ),
      );
      return null;
    }
  }

  @override
  void getGroupMembersInfoThrottle({
    required String groupID,
    required List<String> memberList,
    Function? callBack,
  }) async {
    if (callBack != null) {
      groupInfoCallBackList.add(callBack);
      throttleGetGroupInfo({"groupID": groupID, "memberList": memberList});
    }
  }

  @override
  Future<ImValueCallback<List<ImGroupMemberFullInfo>>> getGroupMembersInfo({
    required String groupID,
    required List<String> memberList,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getGroupManager()
        .getGroupMembersInfo(groupID: groupID, memberList: memberList);
    if (res.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
        ),
      );
    }
    return res;
  }

  @override
  Future<ImValueCallback<ImGroupMemberInfoResult>> getGroupMemberList({
    required String groupID,
    required GroupMemberFilterTypeEnum filter,
    required String nextSeq,
    int count = 15,
    int offset = 0,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getGroupManager()
        .getGroupMemberList(
          groupID: groupID,
          filter: filter,
          nextSeq: nextSeq,
          count: count,
          offset: offset,
        );
    if (res.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
        ),
      );
    }
    return res;
  }

  @override
  Future<ImCallback> setGroupInfo({required ImGroupInfo info}) async {
    final result = await ImSDKPlugin.imManager.getGroupManager().setGroupInfo(
      info: info,
    );
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImCallback> setGroupMemberRole({
    required String groupID,
    required String userID,
    required GroupMemberRoleType role,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getGroupManager()
        .setGroupMemberRole(groupID: groupID, userID: userID, role: role);
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImCallback> muteGroupMember({
    required String groupID,
    required String userID,
    required int seconds,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getGroupManager()
        .muteGroupMember(groupID: groupID, userID: userID, seconds: seconds);
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImCallback> setGroupMemberInfo({
    required String groupID,
    required String userID,
    String? nameCard,
    Map<String, String>? customInfo,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getGroupManager()
        .setGroupMemberInfo(
          groupID: groupID,
          userID: userID,
          nameCard: nameCard,
          customInfo: customInfo,
        );
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImCallback> kickGroupMember({
    required String groupID,
    required List<String> memberList,
    String? reason,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getGroupManager()
        .kickGroupMember(
          groupID: groupID,
          memberList: memberList,
          reason: reason,
        );
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImValueCallback<List<ImGroupMemberOperationResult>>>
  inviteUserToGroup({
    required String groupID,
    required List<String> userList,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getGroupManager()
        .inviteUserToGroup(groupID: groupID, userList: userList);
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImValueCallback<List<ImGroupInfo>>> searchGroups({
    required ImGroupSearchParam searchParam,
  }) async {
    final result = await ImSDKPlugin.imManager.getGroupManager().searchGroups(
      searchParam: searchParam,
    );
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImCallback> joinGroup({
    required String groupID,
    required String message,
  }) async {
    final result = await ImSDKPlugin.imManager.joinGroup(
      groupID: groupID,
      message: message,
    );
    if (result.code != 0) {
      String recommendText = ErrorMessageConverter.getErrorMessage(result.code);
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
          infoRecommendText: recommendText,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImValueCallback<GroupMemberInfoSearchResult>> searchGroupMembers({
    required ImGroupMemberSearchParam searchParam,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getGroupManager()
        .searchGroupMembers(param: searchParam);
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<void> setGroupListener(ImGroupListener? listener) async {
    final result = await ImSDKPlugin.imManager
        .getGroupManager()
        .setGroupListener(listener);
    return result;
  }

  @override
  Future<ImValueCallback<ImGroupApplicationResult>>
  getGroupApplicationList() async {
    final result = await ImSDKPlugin.imManager
        .getGroupManager()
        .getGroupApplicationList();
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImCallback> acceptGroupApplication({
    required String groupID,
    required String fromUser,
    required String toUser,
    required int type,
    required int addTime,
    String? reason,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getGroupManager()
        .acceptGroupApplication(
          groupID: groupID,
          fromUser: fromUser,
          toUser: toUser,
          addTime: addTime,
          type: GroupApplicationTypeEnum.values[type],
          reason: reason ?? "",
        );
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }

  @override
  Future<ImCallback> refuseGroupApplication({
    String? reason,
    required int addTime,
    required String groupID,
    required String fromUser,
    required String toUser,
    required GroupApplicationTypeEnum type,
  }) async {
    final result = await ImSDKPlugin.imManager
        .getGroupManager()
        .refuseGroupApplication(
          groupID: groupID,
          fromUser: fromUser,
          toUser: toUser,
          type: type,
          addTime: addTime,
          reason: reason,
        );
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
        ),
      );
    }
    return result;
  }
}
