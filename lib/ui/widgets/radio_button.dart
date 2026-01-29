import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';

class CheckBoxButton extends ImUikitStatelessWidget {
  final bool isChecked;
  final Function(bool isChecked)? onChanged;
  final bool disabled;
  final bool onlyShow;
  final double? size;

  CheckBoxButton({
    this.disabled = false,
    super.key,
    this.size,
    this.onlyShow = false,
    required this.isChecked,
    this.onChanged,
  });

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    BoxDecoration boxDecoration = !isChecked
        ? BoxDecoration(
            border: Border.all(color: hexToColor("888888")),
            shape: BoxShape.circle,
            color: Colors.white,
          )
        : BoxDecoration(shape: BoxShape.circle, color: theme.primaryColor);

    if (disabled) {
      boxDecoration = const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey,
      );
    }
    return Center(
      child: onlyShow
          ? Container(
              height: size ?? 22,
              width: size ?? 22,
              decoration: boxDecoration,
              child: Icon(
                Icons.check,
                size: size != null ? (size! / 2) : 11,
                color: Colors.white,
              ),
            )
          : InkWell(
              onTap: () {
                if (onChanged != null && !disabled) {
                  onChanged!(!isChecked);
                }
              },
              child: Container(
                height: size ?? 22,
                width: size ?? 22,
                decoration: boxDecoration,
                child: Icon(
                  Icons.check,
                  size: size != null ? (size! / 2) : 11,
                  color: Colors.white,
                ),
              ),
            ),
    );
  }
}
