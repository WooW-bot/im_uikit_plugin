import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class GroupProfileType extends ImUikitStatelessWidget {
  GroupProfileType({super.key});

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    String groupType;
    final model = Provider.of<UiGroupProfileModel>(context);
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;

    final type = GroupType.fromValue(model.groupInfo?.groupType);
    switch (type) {
      case GroupType.avChatRoom:
        groupType = TIM_t("聊天室");
        break;
      case GroupType.meeting:
        groupType = TIM_t("会议群");
        break;
      case GroupType.public:
        groupType = TIM_t("公开群");
        break;
      case GroupType.work:
        groupType = TIM_t("工作群");
        break;
      case GroupType.community:
        groupType = TIM_t("社群");
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: isDesktopScreen
            ? null
            : Border(
                bottom: BorderSide(
                  color: theme.weakDividerColor ?? CommonColor.weakDividerColor,
                ),
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            TIM_t("群类型"),
            style: TextStyle(
              fontSize: isDesktopScreen ? 14 : 16,
              color: theme.darkTextColor,
            ),
          ),
          Text(
            groupType,
            style: TextStyle(
              fontSize: isDesktopScreen ? 14 : 16,
              color: theme.weakTextColor,
            ),
          ),
        ],
      ),
    );
  }
}
