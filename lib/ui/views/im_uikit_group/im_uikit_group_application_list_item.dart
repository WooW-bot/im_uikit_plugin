import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';

enum ApplicationStatus { none, accept, refuse }

class ImUikitGroupApplicationListItem extends StatefulWidget {
  final ImGroupApplication applicationInfo;

  const ImUikitGroupApplicationListItem({
    super.key,
    required this.applicationInfo,
  });

  @override
  State<StatefulWidget> createState() => ImUikitGroupApplicationListItemState();
}

class ImUikitGroupApplicationListItemState
    extends ImUikitState<ImUikitGroupApplicationListItem> {
  ApplicationStatus applicationStatus = ApplicationStatus.none;

  String _getUserName() {
    if (widget.applicationInfo.fromUserNickName != null &&
        widget.applicationInfo.fromUserNickName!.isNotEmpty &&
        widget.applicationInfo.fromUserNickName !=
            widget.applicationInfo.fromUser) {
      return "${widget.applicationInfo.fromUserNickName} (${widget.applicationInfo.fromUser})";
    } else {
      return "${widget.applicationInfo.fromUser}";
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            child: SizedBox(
              height: 40,
              width: 40,
              child: Avatar(
                faceUrl: widget.applicationInfo.fromUserFaceUrl ?? "",
                showName:
                    widget.applicationInfo.fromUserNickName ??
                    widget.applicationInfo.fromUser ??
                    "",
              ),
            ),
          ),
          Column(
            children: [
              Text(
                _getUserName(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.darkTextColor,
                ),
              ),
              Text(
                _getUserName(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.darkTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
