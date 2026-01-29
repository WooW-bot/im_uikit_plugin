import 'package:flutter/material.dart';

import 'base_life_cycle.dart';

class AddGroupLifeCycle {
  /// 添加或加入群组前拦截
  /// 返回 `true` 继续添加，返回 `false` 阻止添加
  /// 你可以在这里弹出二次确认框
  FutureBool Function(String groupID, String message, [BuildContext? context])
  shouldAddGroup;

  AddGroupLifeCycle({
    this.shouldAddGroup = DefaultLifeCycle.defaultAddGroupHandler,
  });
}
