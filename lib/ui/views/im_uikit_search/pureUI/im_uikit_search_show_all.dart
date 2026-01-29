// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';

class ImUikitSearchShowAll extends ImUikitStatelessWidget {
  final String textShow;
  final VoidCallback? onClick;
  final bool isNeedMoreBottom;

  ImUikitSearchShowAll({
    super.key,
    this.onClick,
    required this.textShow,
    this.isNeedMoreBottom = false,
  });

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    return InkWell(
      onTap: onClick,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(color: hexToColor("DBDBDB"), width: 0.5),
          ),
        ),
        padding: EdgeInsets.fromLTRB(0, 8, 0, (isNeedMoreBottom ? 24 : 8)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.search, color: hexToColor("979797")),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(left: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      // height: 24,
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        textShow,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: isDesktopScreen ? 14 : 16.0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Icon(Icons.expand_more, color: hexToColor("979797")),
          ],
        ),
      ),
    );
  }
}
