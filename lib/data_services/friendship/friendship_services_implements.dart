import 'package:im_sdk_plugin/listener/im_friendship_listener.dart';
import 'package:im_sdk_plugin/models/im_user_status.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/friendship/friendship_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/im_uikit_plugin.dart';
import 'package:im_uikit_plugin/ui/utils/error_message_converter.dart';

class FriendshipServicesImpl implements FriendshipServices {
  final CoreServicesImpl _coreService = serviceLocator<CoreServicesImpl>();

  @override
  Future<List<ImFriendInfoResult>?> getFriendsInfo({
    required List<String> userIDList,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .getFriendsInfo(userIDList: userIDList);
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
  Future<List<ImUserFullInfo>?> getUsersInfo({
    required List<String> userIDList,
  }) async {
    final res = await ImSDKPlugin.imManager.getUsersInfo(
      userIDList: userIDList,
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
  Future<List<ImFriendOperationResult>?> addToBlackList({
    required List<String> userIDList,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .addToBlackList(userIDList: userIDList);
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
  Future<ImValueCallback<ImFriendOperationResult>> addFriend({
    required String userID,
    required FriendTypeEnum addType,
    String? remark,
    String? friendGroup,
    String? addSource,
    String? addWording,
  }) async {
    final result = await ImSDKPlugin.imManager.getFriendshipManager().addFriend(
      userID: userID,
      addType: addType,
      remark: remark,
      addWording: addWording,
      friendGroup: friendGroup,
      addSource: addSource,
    );
    if (result.code != 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
          infoRecommendText: /*TIM_t(*/ "好友添加失败" /*)*/,
        ),
      );
    } else if (result.code == 0 && result.data?.resultCode != 0) {
      String recommendText = "";
      if (result.data != null && result.data!.resultCode != null) {
        recommendText = ErrorMessageConverter.getErrorMessage(
          result.data!.resultCode!,
        );
      }
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.code == 0 ? result.data?.resultInfo : result.msg,
          errorCode: result.code == 0 ? result.data?.resultCode : result.code,
          infoRecommendText: recommendText,
        ),
      );
    } else {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: result.msg,
          errorCode: result.code,
          infoRecommendText: "好友添加成功",
        ),
      );
    }

    return result;
  }

  @override
  Future<List<ImFriendOperationResult>?> deleteFromBlackList({
    required List<String> userIDList,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .deleteFromBlackList(userIDList: userIDList);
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
  Future<List<ImFriendOperationResult>?> deleteFromFriendList({
    required List<String> userIDList,
    required FriendTypeEnum deleteType,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .deleteFromFriendList(userIDList: userIDList, deleteType: deleteType);
    if (res.code == 0) {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
          infoRecommendText: "好友删除成功",
        ),
      );
      return res.data;
    } else {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
          infoRecommendText: "好友删除失败",
        ),
      );
      return null;
    }
  }

  @override
  Future<List<ImFriendInfo>?> getFriendList() async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .getFriendList();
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
  Future<List<ImFriendInfo>?> getBlackList() async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .getBlackList();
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
  Future<List<ImFriendCheckResult>?> checkFriend({
    required List<String> userIDList,
    required FriendTypeEnum checkType,
  }) async {
    final res = await ImSDKPlugin.imManager.getFriendshipManager().checkFriend(
      userIDList: userIDList,
      checkType: checkType,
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
  Future<void> setFriendListener(ImFriendshipListener? listener) {
    return ImSDKPlugin.imManager.getFriendshipManager().setFriendListener(
      listener,
    );
  }

  @override
  Future<ImFriendApplicationResult?> getFriendApplicationList() async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .getFriendApplicationList();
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
  Future<ImFriendOperationResult?> acceptFriendApplication({
    required FriendResponseTypeEnum responseType,
    required FriendApplicationTypeEnum type,
    required String userID,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .acceptFriendApplication(
          responseType: responseType,
          type: type,
          userID: userID,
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
  Future<ImFriendOperationResult?> refuseFriendApplication({
    required FriendApplicationTypeEnum type,
    required String userID,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .refuseFriendApplication(type: type, userID: userID);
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
  Future<ImCallback> setFriendInfo({
    required String userID,
    String? friendRemark,
    Map<String, String>? friendCustomInfo,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .setFriendInfo(
          friendRemark: friendRemark,
          friendCustomInfo: friendCustomInfo,
          userID: userID,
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
  Future<List<ImFriendInfoResult>?> searchFriends({
    required ImFriendSearchParam searchParam,
  }) async {
    final res = await ImSDKPlugin.imManager
        .getFriendshipManager()
        .searchFriends(searchParam: searchParam);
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
  Future<List<ImUserStatus>> getUserStatus({
    required List<String> userIDList,
  }) async {
    final res = await ImSDKPlugin.imManager.getUserStatus(
      userIDList: userIDList,
    );
    if (res.code == 0) {
      return res.data ?? [];
    } else {
      _coreService.callOnCallback(
        ImUikitCallback(
          type: CallbackType.apiError,
          errorMsg: res.msg,
          errorCode: res.code,
        ),
      );
      return [];
    }
  }
}
