import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/data_services/core/im_uikit_wide_modal_operation_key.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/widgets/forward_message_screen.dart';
import 'package:im_uikit_plugin/ui/widgets/wide_popup.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class MultiSelectPanel extends ImUikitStatelessWidget {
  final int forwardMsgNumLimit = 30;

  final ConvType conversationType;

  MultiSelectPanel({super.key, required this.conversationType});

  _handleForwardMessage(
    BuildContext context,
    bool isMergerForward,
    UiChatSeparateViewModel model,
  ) {
    // 是否有选中消息
    if (model.getSelectedMessageList().isEmpty) {
      onImCallback(
        ImUikitCallback(
          type: CallbackType.info,
          infoRecommendText: TIM_t("请选择要操作的消息！"),
        ),
      );
      return;
    }

    for (var ImMessage in model.getSelectedMessageList()) {
      // 失败消息不支持转发
      if (ImMessage.status == MessageStatus.sendFail.value) {
        onImCallback(
          ImUikitCallback(
            type: CallbackType.info,
            infoRecommendText: TIM_t("发送失败消息不支持转发！"),
          ),
        );
        return;
      }

      // 投票消息不支持转发
      if (model.isVoteMessage(ImMessage)) {
        onImCallback(
          ImUikitCallback(
            type: CallbackType.info,
            infoRecommendText: TIM_t("投票消息不支持转发！"),
          ),
        );
        return;
      }
    }

    // 逐条转发限制在 30 条以内
    if (!isMergerForward &&
        model.getSelectedMessageList().length > forwardMsgNumLimit) {
      _showForwardLimitDialog(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ForwardMessageScreen(
          model: model,
          isMergerForward: isMergerForward,
          conversationType: conversationType,
        ),
      ),
    );
  }

  // 弹出逐条转发超限的对话框
  Future<bool?> _showForwardLimitDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return CupertinoAlertDialog(
          title: Text(TIM_t("转发消息过多，暂不支持逐条转发")),
          actions: [
            CupertinoDialogAction(
              child: Text(TIM_t("确定")),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
            CupertinoDialogAction(
              child: Text(TIM_t("取消")),
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  _handleForwardMessageWide(
    BuildContext context,
    bool isMergerForward,
    UiChatSeparateViewModel model,
  ) {
    UikitWidePopup.showPopupWindow(
      operationKey: UikitWideModalOperationKey.forward,
      context: context,
      isDarkBackground: false,
      title: TIM_t("转发"),
      submitWidget: Text(TIM_t("发送")),
      width: MediaQuery.of(context).size.width * 0.5,
      height: MediaQuery.of(context).size.height * 0.8,
      onSubmit: () {
        forwardMessageScreenKey.currentState?.handleForwardMessage();
      },
      child: (onClose) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: ForwardMessageScreen(
          model: model,
          key: forwardMessageScreenKey,
          onClose: onClose,
          isMergerForward: isMergerForward,
          conversationType: conversationType,
        ),
      ),
    );
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    final UiChatSeparateViewModel model = Provider.of<UiChatSeparateViewModel>(
      context,
    );

    return UikitScreenUtils.getDeviceWidget(
      context: context,
      desktopWidget: Container(
        decoration: BoxDecoration(
          color: theme.selectPanelBgColor ?? theme.primaryColor,
          border: Border(
            top: BorderSide(
              color: theme.weakDividerColor ?? Colors.grey,
              width: 1.0,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.center,
                spacing: 64,
                children: [
                  Column(
                    children: [
                      IconButton(
                        icon: Image.asset(
                          'images/forward.png',
                          package: 'tencent_cloud_chat_uikit',
                          color: theme.selectPanelTextIconColor,
                        ),
                        iconSize: 30,
                        onPressed: () {
                          _handleForwardMessageWide(context, false, model);
                        },
                      ),
                      Text(
                        TIM_t("逐条转发"),
                        style: TextStyle(
                          color: hexToColor("646a73"),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      IconButton(
                        icon: Image.asset(
                          'images/merge_forward.png',
                          package: 'tencent_cloud_chat_uikit',
                          color: theme.selectPanelTextIconColor,
                        ),
                        iconSize: 30,
                        onPressed: () {
                          _handleForwardMessageWide(context, true, model);
                        },
                      ),
                      Text(
                        TIM_t("合并转发"),
                        style: TextStyle(
                          color: theme.selectPanelTextIconColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      IconButton(
                        icon: Image.asset(
                          'images/delete.png',
                          package: 'tencent_cloud_chat_uikit',
                          color: theme.selectPanelTextIconColor,
                        ),
                        iconSize: 30,
                        onPressed: () {
                          UikitWidePopup.showSecondaryConfirmDialog(
                            operationKey: UikitWideModalOperationKey
                                .confirmDeleteMessages,
                            context: context,
                            text: TIM_t("确定删除已选消息"),
                            theme: theme,
                            onCancel: () {},
                            onConfirm: () async {
                              model.deleteSelectedMsg();
                              model.updateMultiSelectStatus(false);
                            },
                          );
                        },
                      ),
                      Text(
                        TIM_t("删除"),
                        style: TextStyle(
                          color: theme.selectPanelTextIconColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () {
                      model.updateMultiSelectStatus(false);
                    },
                    child: Icon(Icons.close, color: theme.darkTextColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      defaultWidget: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: theme.weakDividerColor ?? CommonColor.weakDividerColor,
            ),
          ),
          color: theme.selectPanelBgColor ?? theme.primaryColor,
        ),
        padding: const EdgeInsets.only(top: 12, bottom: 48),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                IconButton(
                  icon: Image.asset(
                    'images/forward.png',
                    package: 'tencent_cloud_chat_uikit',
                    color: theme.selectPanelTextIconColor,
                  ),
                  iconSize: 40,
                  onPressed: () {
                    _handleForwardMessage(context, false, model);
                  },
                ),
                Text(
                  TIM_t("逐条转发"),
                  style: TextStyle(
                    color: theme.selectPanelTextIconColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            Column(
              children: [
                IconButton(
                  icon: Image.asset(
                    'images/merge_forward.png',
                    package: 'tencent_cloud_chat_uikit',
                    color: theme.selectPanelTextIconColor,
                  ),
                  iconSize: 40,
                  onPressed: () {
                    _handleForwardMessage(context, true, model);
                  },
                ),
                Text(
                  TIM_t("合并转发"),
                  style: TextStyle(
                    color: theme.selectPanelTextIconColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            Column(
              children: [
                IconButton(
                  icon: Image.asset(
                    'images/delete.png',
                    package: 'tencent_cloud_chat_uikit',
                    color: theme.selectPanelTextIconColor,
                  ),
                  iconSize: 40,
                  onPressed: () {
                    showCupertinoModalPopup<String>(
                      context: context,
                      builder: (BuildContext context) {
                        return CupertinoActionSheet(
                          title: Text(TIM_t("确定删除已选消息")),
                          cancelButton: CupertinoActionSheetAction(
                            onPressed: () {
                              Navigator.pop(context, "cancel");
                            },
                            isDefaultAction: false,
                            child: Text(TIM_t("取消")),
                          ),
                          actions: [
                            CupertinoActionSheetAction(
                              onPressed: () {
                                model.deleteSelectedMsg();
                                model.updateMultiSelectStatus(false);
                                Navigator.pop(context, "cancel");
                              },
                              isDefaultAction: false,
                              child: Text(
                                TIM_t("删除"),
                                style: TextStyle(color: theme.cautionColor),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
                Text(
                  TIM_t("删除"),
                  style: TextStyle(
                    color: theme.selectPanelTextIconColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
