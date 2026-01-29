import 'package:flutter/cupertino.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_ui_group_search_msg.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_add_opt.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_detail_card.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_manage.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_member_title.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_message_disturb.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_name_card.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_notification.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_pin_conversation.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_type.dart';

class ImUikitGroupProfileWidget {
  static Widget detailCard({
    required ImGroupInfo groupInfo,
    bool isHavePermission = false,

    /// You can deal with updating group name manually, or UIKIt do it automatically.
    Function(String updateGroupName)? updateGroupName,
  }) {
    return GroupProfileDetailCard(
      groupInfo: groupInfo,
      isHavePermission: isHavePermission,
      updateGroupName: updateGroupName,
    );
  }

  static Widget memberTile() {
    return GroupMemberTitle();
  }

  static Widget groupNotification({bool isHavePermission = false}) {
    return GroupProfileNotification(isHavePermission: isHavePermission);
  }

  static Widget groupManage() {
    return const GroupProfileGroupManage();
  }

  static Widget searchMessage(Function(ImConversation?) onJumpToSearch) {
    return GroupProfileGroupSearch(onJumpToSearch: onJumpToSearch);
  }

  static Widget operationDivider(UiTheme theme) {
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor() == DeviceType.Desktop;
    return Container(
      color: theme.weakDividerColor,
      height: isDesktopScreen ? 1 : 10,
    );
  }

  static Widget groupType() {
    return GroupProfileType();
  }

  static Widget groupAddOpt() {
    return GroupProfileAddOpt();
  }

  static Widget nameCard() {
    return const GroupProfileNameCard();
  }

  static Widget messageDisturb() {
    return GroupMessageDisturb();
  }

  static Widget pinedConversation() {
    return GroupPinConversation();
  }
}
