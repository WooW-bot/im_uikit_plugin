import 'package:im_sdk_plugin/im_sdk_plugin.dart';

class UserProfile {
  late ImFriendInfo? friendInfo;
  late ImConversation? conversation;

  UserProfile({required this.friendInfo, required this.conversation});
}
