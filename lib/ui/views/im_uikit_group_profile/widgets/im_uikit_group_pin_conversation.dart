import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_profile/widget/im_uikit_operation_item.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class GroupPinConversation extends ImUikitStatelessWidget {
  GroupPinConversation({super.key});

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final model = Provider.of<UiGroupProfileModel>(context);
    final isPined = model.conversation?.isPinned ?? false;
    return ImUikitOperationItem(
      isEmpty: false,
      operationName: TIM_t("置顶聊天"),
      type: "switch",
      isUseCheckedBoxOnWide: true,
      operationValue: isPined,
      onSwitchChange: (value) {
        model.pinedConversation(value);
      },
    );
  }
}
