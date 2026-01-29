import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/message.dart';

class ImUikitGroupTipsElem extends StatefulWidget {
  final ImGroupTipsElem groupTipsElem;
  final List<ImGroupMemberFullInfo?> groupMemberList;

  const ImUikitGroupTipsElem({
    super.key,
    required this.groupMemberList,
    required this.groupTipsElem,
  });

  @override
  State<ImUikitGroupTipsElem> createState() => _ImUikitGroupTipsElemState();
}

class _ImUikitGroupTipsElemState extends ImUikitState<ImUikitGroupTipsElem> {
  String groupTipsAbstractText = "";

  @override
  void initState() {
    super.initState();
    getText();
  }

  void getText() async {
    final newText = await MessageUtils.groupTipsMessageAbstract(
      widget.groupTipsElem,
      widget.groupMemberList,
    );
    setState(() {
      groupTipsAbstractText = newText;
    });
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    return MessageUtils.wrapMessageTips(
      Text(
        groupTipsAbstractText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: hexToColor("888888"),
        ),
      ),
      theme,
    );
  }
}
