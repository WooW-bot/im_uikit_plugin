import 'package:im_uikit_plugin/business_logic/life_cycle/base_life_cycle.dart';

class BlockListLifeCycle {
  /// 将用户移除黑名单前拦截
  /// 返回 `true` 继续移除，返回 `false` 阻止移除
  /// 你可以在这里弹出二次确认框
  FutureBool Function(List<String> userIDList) shouldDeleteFromBlockList;

  BlockListLifeCycle({
    this.shouldDeleteFromBlockList =
        DefaultLifeCycle.defaultAsyncBooleanHandler,
  });
}
