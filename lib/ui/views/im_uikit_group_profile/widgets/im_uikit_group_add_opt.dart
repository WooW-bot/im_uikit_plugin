import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';
import 'package:im_uikit_plugin/data_services/core/im_uikit_wide_modal_operation_key.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/widgets/column_menu.dart';
import 'package:im_uikit_plugin/ui/widgets/wide_popup.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';
import 'package:provider/provider.dart';

class GroupProfileAddOpt extends ImUikitStatelessWidget {
  GroupProfileAddOpt({super.key});

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    final model = Provider.of<UiGroupProfileModel>(context);
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;

    String addOpt = TIM_t("未知");

    final groupAddOpt = GroupAddOptType.fromValue(model.groupInfo?.groupAddOpt);
    switch (groupAddOpt) {
      case GroupAddOptType.any:
        addOpt = TIM_t("自动审批");
        break;
      case GroupAddOptType.auth:
        addOpt = TIM_t("管理员审批");
        break;
      case GroupAddOptType.forbid:
        addOpt = TIM_t("禁止加群");
        break;
    }

    final actionList = [
      {"label": TIM_t("禁止加群"), "id": GroupAddOptType.forbid.value},
      {"label": TIM_t("自动审批"), "id": GroupAddOptType.any.value},
      {"label": TIM_t("管理员审批"), "id": GroupAddOptType.auth.value},
    ];

    _handleActionTap(int addOpt) async {
      model.setGroupAddOpt(addOpt).then((res) {});
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
      child: InkWell(
        onTapDown: (details) async {
          if (isDesktopScreen) {
            UikitWidePopup.showPopupWindow(
              operationKey: UikitWideModalOperationKey.groupAddOpt,
              isDarkBackground: false,
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              context: context,
              offset: Offset(
                min(
                  details.globalPosition.dx,
                  MediaQuery.of(context).size.width - 186,
                ),
                details.globalPosition.dy,
              ),
              child: (onClose) => UikitColumnMenu(
                data: [
                  ...actionList.map((e) {
                    return ColumnMenuItem(
                      label: e["label"] as String,
                      onClick: () {
                        _handleActionTap(e["id"] as int);
                        onClose();
                      },
                    );
                  }),
                ],
              ),
            );
          } else {
            showCupertinoModalPopup<String>(
              context: context,
              builder: (BuildContext context) {
                return CupertinoActionSheet(
                  title: Text(TIM_t("加群方式")),
                  cancelButton: CupertinoActionSheetAction(
                    onPressed: () {
                      Navigator.pop(context, "cancel");
                    },
                    child: Text(TIM_t("取消")),
                    isDefaultAction: false,
                  ),
                  actions: actionList
                      .map(
                        (e) => CupertinoActionSheetAction(
                          onPressed: () {
                            _handleActionTap(e["id"] as int);
                            Navigator.pop(context, "cancel");
                          },
                          child: Text(
                            e["label"] as String,
                            style: TextStyle(color: theme.primaryColor),
                          ),
                          isDefaultAction: false,
                        ),
                      )
                      .toList(),
                );
              },
            );
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              TIM_t("加群方式"),
              style: TextStyle(
                fontSize: isDesktopScreen ? 14 : 16,
                color: theme.darkTextColor,
              ),
            ),
            Row(
              children: [
                Text(
                  addOpt,
                  style: TextStyle(
                    fontSize: isDesktopScreen ? 14 : 16,
                    color: Colors.black,
                  ),
                ),
                Icon(Icons.keyboard_arrow_right, color: theme.weakTextColor),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
