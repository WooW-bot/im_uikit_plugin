import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class ImUikitProfileUserInfoCardNarrow extends ImUikitStatelessWidget {
  /// User info
  final ImUserFullInfo? userInfo;
  final bool isJumpToPersonalProfile;
  final VoidCallback? onClickAvatar;

  /// If shows the arrow icon on the right
  final bool showArrowRightIcon;

  ImUikitProfileUserInfoCardNarrow({
    super.key,
    this.onClickAvatar,
    this.userInfo,
    @Deprecated(
      "This info card can no longer navigate to default personal profile page automatically, please deal with it manually.",
    )
    this.isJumpToPersonalProfile = false,
    this.showArrowRightIcon = false,
  });

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    final faceUrl = userInfo?.faceUrl ?? "";
    final nickName = userInfo?.nickName ?? "";
    final signature = userInfo?.selfSignature;
    final showName = nickName != "" ? nickName : userInfo?.userId;
    final option1 = signature;
    final signatureText = option1 != null
        ? TIM_t_para("个性签名: {{option1}}", "个性签名: $option1")(option1: option1)
        : TIM_t("暂无个性签名");

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: GestureDetector(
              onTap: onClickAvatar,
              child: Avatar(
                faceUrl: faceUrl,
                isShowBigWhenClick: onClickAvatar == null,
                showName: showName ?? "",
                type: 1,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  child: SelectableText(
                    showName ?? "",
                    style: const TextStyle(fontSize: 18, color: Colors.black),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        "ID:  ",
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.weakTextColor,
                        ),
                      ),
                      SelectableText(
                        userInfo?.userId ?? "",
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.weakTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                SelectableText(
                  signatureText,
                  style: TextStyle(fontSize: 13, color: theme.weakTextColor),
                ),
              ],
            ),
          ),
          showArrowRightIcon
              ? const Icon(Icons.keyboard_arrow_right)
              : Container(),
        ],
      ),
    );
  }
}
