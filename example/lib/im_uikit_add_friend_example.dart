// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/im_uikit_plugin.dart';

class ImUikitAddFriendExample extends StatelessWidget {
  const ImUikitAddFriendExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ImUikitAddFriend(onTapAlreadyFriendsItem: (String userID) {});
  }
}
