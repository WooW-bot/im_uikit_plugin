import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/optimize_utils.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_input.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class GroupMemberSearchTextField extends ImUikitStatelessWidget {
  final Function(String text) onTextChange;

  GroupMemberSearchTextField({super.key, required this.onTextChange});

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    final FocusNode focusNode = FocusNode();

    var debounceFunc = OptimizeUtils.debounce(
      (text) => onTextChange(text),
      const Duration(milliseconds: 300),
    );

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          if (!isDesktopScreen)
            Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(5.0)),
                border: Border.all(
                  color: theme.weakBackgroundColor!,
                  width: 12,
                ),
              ),
              child: TextField(
                onChanged: debounceFunc,
                decoration: InputDecoration(
                  hintText: TIM_t("搜索"),
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
          if (isDesktopScreen)
            ImUikitSearchInput(
              prefixIcon: Icon(
                Icons.search,
                size: 16,
                color: hexToColor("979797"),
              ),
              onChange: (text) {
                focusNode.requestFocus();
                debounceFunc(text);
              },
              focusNode: focusNode,
            ),
          Divider(
            thickness: 1,
            indent: 74,
            endIndent: 0,
            color: theme.weakBackgroundColor,
            height: 0,
          ),
        ],
      ),
    );
  }
}
