import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/im_uikit_search_item_wide.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';

class ImUikitSearchItem extends ImUikitStatelessWidget {
  final String faceUrl;
  final String showName;
  final String lineOne;
  final String? lineOneRight;
  final String? lineTwo;
  final VoidCallback? onClick;

  ImUikitSearchItem({
    super.key,
    required this.faceUrl,
    required this.showName,
    required this.lineOne,
    this.lineTwo,
    this.lineOneRight,
    this.onClick,
  });

  _renderLineOneRight(String? text, UiTheme theme) {
    if (text != null) {
      return Text(
        text,
        style: TextStyle(fontSize: 12, color: theme.weakTextColor),
      );
    } else {
      return Container();
    }
  }

  _renderLineTwo(String? text, UiTheme theme) {
    return (text != null)
        ? Text(
            text,
            style: TextStyle(
              color: theme.weakTextColor,
              height: 1.5,
              fontSize: 14,
            ),
          )
        : Container(height: 0);
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    return UikitScreenUtils.getDeviceWidget(
      context: context,
      defaultWidget: GestureDetector(
        onTap: onClick,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: hexToColor("DBDBDB"), width: 0.5),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [Avatar(faceUrl: faceUrl, showName: showName)],
                ),
              ),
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              lineOne,
                              style: TextStyle(
                                color: theme.darkTextColor,
                                fontSize: 18.0,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            _renderLineOneRight(lineOneRight, theme),
                          ],
                        ),
                      ),
                      _renderLineTwo(lineTwo, theme),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      desktopWidget: ImUikitSearchWideItem(
        lineOneRight: lineOneRight,
        key: key,
        lineTwo: lineTwo,
        onClick: onClick,
        faceUrl: faceUrl,
        showName: showName,
        lineOne: lineOne,
      ),
    );
  }
}
