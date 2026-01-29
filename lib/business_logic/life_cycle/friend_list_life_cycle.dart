import 'package:im_uikit_plugin/business_logic/life_cycle/base_life_cycle.dart';

class FriendListLifeCycle {
  /// 好友列表（联系人列表）渲染或更新前拦截
  FriendListInterceptor friendListWillMount;

  FriendListLifeCycle({
    this.friendListWillMount = DefaultLifeCycle.defaultFriendListHandler,
  });
}
