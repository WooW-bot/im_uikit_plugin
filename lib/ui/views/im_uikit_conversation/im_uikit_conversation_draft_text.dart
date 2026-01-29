import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class ImUikitDraftText extends ImUikitStatelessWidget {
  final BuildContext context;
  final String draftText;
  final double fontSize;

  ImUikitDraftText({
    super.key,
    this.fontSize = 14.0,
    required this.context,
    required this.draftText,
  });

  String _getDraftShowText() {
    final draftShowText = TIM_t("草稿");

    return '[$draftShowText] ';
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    return Row(
      children: [
        Text(
          _getDraftShowText(),
          style: TextStyle(color: theme.conversationItemDraftTextColor),
        ),
        Expanded(
          child: Text(
            draftText,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              height: 1.5,
              color: theme.conversationItemLastMessageTextColor,
              fontSize: fontSize,
            ),
          ),
        ),
      ],
    );
  }
}
