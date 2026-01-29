import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class ImUikitAppBarTitle extends StatelessWidget {
  final Widget? title;
  final String conversationShowName;
  final bool showC2cMessageEditStatus;
  final String fromUser;
  final GestureTapDownCallback? onClick;
  final TextStyle? textStyle;

  const ImUikitAppBarTitle({
    super.key,
    this.title,
    this.textStyle,
    required this.conversationShowName,
    required this.showC2cMessageEditStatus,
    required this.fromUser,
    this.onClick,
  });

  Widget titleText(String text) {
    return InkWell(
      onTapDown: onClick,
      child: Text(
        text,
        style: textStyle ?? const TextStyle(color: Colors.white, fontSize: 17),
      ),
    );
  }

  // String conversationShowName;
  @override
  Widget build(BuildContext context) {
    int status = Provider.of<UiChatGlobalModel>(
      context,
      listen: true,
    ).getC2cMessageEditStatus(fromUser);
    if (status == 0) {
      if (title != null) {
        return title!;
      }
      return titleText(conversationShowName);
    } else {
      if (showC2cMessageEditStatus) {
        return titleText(TIM_t("对方正在输入中..."));
      } else {
        if (title != null) {
          return title!;
        }
        return titleText(conversationShowName);
      }
    }
  }
}
