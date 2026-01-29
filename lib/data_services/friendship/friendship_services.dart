import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_friendship_listener.dart';
import 'package:im_sdk_plugin/models/im_user_status.dart';

abstract class FriendshipServices {
  Future<List<ImFriendInfoResult>?> getFriendsInfo({
    required List<String> userIDList,
  });

  Future<List<ImUserFullInfo>?> getUsersInfo({
    required List<String> userIDList,
  });

  Future<List<ImFriendOperationResult>?> addToBlackList({
    required List<String> userIDList,
  });

  Future<ImValueCallback<ImFriendOperationResult>> addFriend({
    required String userID,
    required FriendTypeEnum addType,
    String? remark,
    String? friendGroup,
    String? addSource,
    String? addWording,
  });

  Future<List<ImFriendOperationResult>?> deleteFromBlackList({
    required List<String> userIDList,
  });

  Future<List<ImFriendOperationResult>?> deleteFromFriendList({
    required List<String> userIDList,
    required FriendTypeEnum deleteType,
  });

  Future<List<ImFriendInfo>?> getFriendList();

  Future<List<ImFriendInfoResult>?> searchFriends({
    required ImFriendSearchParam searchParam,
  });

  Future<List<ImFriendInfo>?> getBlackList();

  Future<List<ImFriendCheckResult>?> checkFriend({
    required List<String> userIDList,
    required FriendTypeEnum checkType,
  });

  Future<void> setFriendListener(ImFriendshipListener? listener);

  Future<ImFriendApplicationResult?> getFriendApplicationList();

  Future<ImFriendOperationResult?> acceptFriendApplication({
    required FriendResponseTypeEnum responseType,
    required FriendApplicationTypeEnum type,
    required String userID,
  });

  Future<ImFriendOperationResult?> refuseFriendApplication({
    required FriendApplicationTypeEnum type,
    required String userID,
  });

  Future<ImCallback> setFriendInfo({
    required String userID,
    String? friendRemark,
    Map<String, String>? friendCustomInfo,
  });

  Future<List<ImUserStatus>> getUserStatus({required List<String> userIDList});
}
