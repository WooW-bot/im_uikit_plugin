import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_profile/widget/im_uikit_operation_item.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class GroupMessageDisturb extends ImUikitStatelessWidget {
  GroupMessageDisturb({Key? key}) : super(key: key);

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final model = Provider.of<UiGroupProfileModel>(context);
    final isShowDisturb = model.groupInfo?.groupType == "Meeting" ? false : true;
    final isDisturb = model.conversation?.recvOpt != 0;
    if (!isShowDisturb) {
      return Container();
    }
    return ImUikitOperationItem(
      isEmpty: false,
      operationName: TIM_t("消息免打扰"),
      type: "switch",
      isUseCheckedBoxOnWide: true,
      operationValue: isDisturb,
      onSwitchChange: (value) {
        model.setMessageDisturb(value);
      },
    );
  }
}
