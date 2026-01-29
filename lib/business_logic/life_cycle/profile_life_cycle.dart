import 'package:im_uikit_plugin/business_logic/life_cycle/base_life_cycle.dart';

class ProfileLifeCycle {
  /// 将联系人加入黑名单前拦截
  /// 返回 `true` 继续加入，返回 `false` 阻止加入
  /// 你可以在这里弹出二次确认框
  FutureBool Function(String userID) shouldAddToBlockList;

  /// 删除联系人或好友前拦截
  /// 返回 `true` 继续删除，返回 `false` 阻止删除
  /// 你可以在这里弹出二次确认框
  FutureBool Function(String userID) shouldDeleteFriend;

  /// 添加好友或联系人前拦截
  /// 返回 `true` 继续添加，返回 `false` 阻止添加
  /// 你可以在这里弹出二次确认框
  FutureBool Function(String userID) shouldAddFriend;

  /// 获取到好友或联系人信息后，渲染到个人资料页前拦截
  FriendInfoInterceptor didGetFriendInfo;

  /// 好友备注更新后的回调
  FutureBool Function(String userID) didUpdateRemark;

  ProfileLifeCycle({
    this.didUpdateRemark = DefaultLifeCycle.defaultAsyncBooleanHandler,
    this.didGetFriendInfo = DefaultLifeCycle.defaultFriendInfoHandler,
    this.shouldAddToBlockList = DefaultLifeCycle.defaultAsyncBooleanHandler,
    this.shouldAddFriend = DefaultLifeCycle.defaultAsyncBooleanHandler,
    this.shouldDeleteFriend = DefaultLifeCycle.defaultAsyncBooleanHandler,
  });
}
