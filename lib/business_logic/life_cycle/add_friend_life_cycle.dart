import 'package:flutter/material.dart';

import 'base_life_cycle.dart';

class AddFriendLifeCycle {
  /// 添加好友或联系人前拦截
  /// 返回 `true` 继续添加，返回 `false` 阻止添加
  /// 你可以在这里弹出二次确认框
  FutureBool Function(
    String userID,
    String? remark,
    String? friendGroup,
    String? addWording, [
    BuildContext? context,
  ])
  shouldAddFriend;

  AddFriendLifeCycle({
    this.shouldAddFriend = DefaultLifeCycle.defaultAddFriendHandler,
  });
}
