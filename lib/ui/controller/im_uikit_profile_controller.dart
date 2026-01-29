import 'package:flutter/cupertino.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_profile_view_model.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/widgets/text_input_bottom_sheet.dart';

class ImUikitProfileController {
  late UiProfileViewModel model;

  /// Remove a user from friend or contact
  Future<ImFriendOperationResult?> deleteFriend(String userID) {
    return model.deleteFriend(userID);
  }

  /// Deprecated: Please use [pinConversation] instead. Pin the conversation to the top
  @Deprecated("Please use [pinConversation] instead")
  Future<ImCallback> pinedConversation(bool isPined, String convID) {
    return model.pinedConversation(isPined, convID);
  }

  /// pin the conversation to the top
  Future<ImCallback> pinConversation(bool isPined, String convID) {
    return model.pinedConversation(isPined, convID);
  }

  /// add a user to block list
  Future<List<ImFriendOperationResult>?> addUserToBlackList(
    bool shouldAdd,
    String userID,
  ) {
    return model.addToBlackList(shouldAdd, userID);
  }

  /// Change the friend adding request verification method,
  /// 0 represents "Accept all friend request",
  /// 1 represents "Require approval for friend requests",
  /// 2 represents "reject all friend requests".
  Future<ImCallback> changeFriendVerificationMethod(int allowType) {
    return model.changeFriendVerificationMethod(allowType);
  }

  /// update the remarks for other users,
  Future<ImCallback> updateRemarks(String userID, String remark) {
    return model.updateRemarks(userID, remark);
  }

  /// set the message from a specific user as not disturb, mute notification
  Future<ImCallback> setMessageDisturb(String userID, bool isDisturb) {
    return model.setMessageDisturb(userID, isDisturb);
  }

  /// Show the text input bottom sheet
  showTextInputBottomSheet({
    required BuildContext context,
    required String title,
    required String tips,
    required Function(String text) onSubmitted,
    required UiTheme theme,
    Offset? initOffset,
    String? initText,
  }) {
    TextInputBottomSheet.showTextInputBottomSheet(
      context: context,
      title: title,
      tips: tips,
      onSubmitted: onSubmitted,
      theme: theme,
      initOffset: initOffset,
      initText: initText,
    );
  }

  /// Load the profile data
  loadData(String userID) {
    model.loadData(userID: userID);
  }

  dispose() {
    model.dispose();
  }

  /// Add a user as friend or contact
  Future<ImFriendOperationResult?> addFriend(String userID) {
    return model.addFriend(userID);
  }

  Future<ImCallback> updateSelfSignature(String selfSignature) {
    ImUserFullInfo userFullInfo = ImUserFullInfo();
    userFullInfo.selfSignature = selfSignature;
    return model.updateSelfInfo(userFullInfo);
  }

  Future<ImCallback> updateNickName(String nickName) {
    ImUserFullInfo userFullInfo = ImUserFullInfo();
    userFullInfo.nickName = nickName;
    return model.updateSelfInfo(userFullInfo);
  }

  /// 1：男 2：女
  Future<ImCallback> updateGender(int gender) {
    ImUserFullInfo userFullInfo = ImUserFullInfo();
    userFullInfo.gender = gender;
    return model.updateSelfInfo(userFullInfo);
  }

  Future<ImCallback> updateBirthday(String birthday) {
    ImUserFullInfo userFullInfo = ImUserFullInfo();
    userFullInfo.birthday = birthday;
    return model.updateSelfInfo(userFullInfo);
  }

  Future<ImCallback> updateAvatar(String url) {
    ImUserFullInfo userFullInfo = ImUserFullInfo();
    userFullInfo.faceUrl = url;
    return model.updateSelfInfo(userFullInfo);
  }
}
