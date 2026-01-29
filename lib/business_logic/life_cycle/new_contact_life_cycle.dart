import 'package:im_uikit_plugin/business_logic/life_cycle/base_life_cycle.dart';

class NewContactLifeCycle {
  /// 接受其他用户的好友或联系人申请前拦截
  /// 返回 `true` 继续接受，返回 `false` 阻止接受
  /// 你可以在这里弹出二次确认框
  FutureBool Function(String userID) shouldAcceptContactApplication;

  /// 拒绝其他用户的好友或联系人申请前拦截
  /// 返回 `true` 继续拒绝，返回 `false` 阻止拒绝
  /// 你可以在这里弹出二次确认框
  FutureBool Function(String userID) shouldRefuseContactApplication;

  NewContactLifeCycle({
    this.shouldAcceptContactApplication =
        DefaultLifeCycle.defaultAsyncBooleanHandler,
    this.shouldRefuseContactApplication =
        DefaultLifeCycle.defaultAsyncBooleanHandler,
  });
}
