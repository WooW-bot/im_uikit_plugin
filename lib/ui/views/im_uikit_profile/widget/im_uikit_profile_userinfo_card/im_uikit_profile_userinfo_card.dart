// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter/cupertino.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_profile/widget/im_uikit_profile_userinfo_card/im_uikit_profile_userinfo_card_narrow.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_profile/widget/im_uikit_profile_userinfo_card/im_uikit_profile_userinfo_card_wide.dart';

class ImUikitProfileUserInfoCard extends StatelessWidget {
  /// User info
  final ImUserFullInfo? userInfo;
  final bool isJumpToPersonalProfile;
  final VoidCallback? onClickAvatar;

  /// If shows the arrow icon on the right
  final bool showArrowRightIcon;

  const ImUikitProfileUserInfoCard({
    super.key,
    this.userInfo,
    @Deprecated(
      "This info card can no longer navigate to default personal profile page automatically, please deal with it manually.",
    )
    this.isJumpToPersonalProfile = false,
    this.showArrowRightIcon = false,
    this.onClickAvatar,
  });

  @override
  Widget build(BuildContext context) {
    return UikitScreenUtils.getDeviceWidget(
      context: context,
      defaultWidget: ImUikitProfileUserInfoCardNarrow(
        userInfo: userInfo,
        isJumpToPersonalProfile: isJumpToPersonalProfile,
        showArrowRightIcon: showArrowRightIcon,
        onClickAvatar: onClickAvatar,
      ),
      desktopWidget: ImUikitProfileUserInfoCardWide(
        userInfo: userInfo,
        onClickAvatar: onClickAvatar,
        isJumpToPersonalProfile: isJumpToPersonalProfile,
        showArrowRightIcon: showArrowRightIcon,
      ),
      mobileWidget: ImUikitProfileUserInfoCardNarrow(
        userInfo: userInfo,
        onClickAvatar: onClickAvatar,
        isJumpToPersonalProfile: isJumpToPersonalProfile,
        showArrowRightIcon: showArrowRightIcon,
      ),
    );
  }
}
