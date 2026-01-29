
import 'package:im_uikit_plugin/business_logic/life_cycle/base_life_cycle.dart';

class GroupProfileLifeCycle {
  /// 用户主动退群或被踢出群组后，是否导航回首页或会话列表页
  Future<void> Function() didLeaveGroup;

  GroupProfileLifeCycle({
    this.didLeaveGroup = DefaultLifeCycle.defaultLeaveGroupHandler,
  });
}
