// ignore_for_file: empty_catches

import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/models/im_user_status.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/utils/time_ago.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_conversation/im_uikit_conversation_last_msg.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';
import 'package:im_uikit_plugin/ui/widgets/unread_message.dart';

typedef LastMessageBuilder =
    Widget? Function(ImMessage? lastMsg, List<ImGroupAtInfo?> groupAtInfoList);

class ImUikitConversationItem extends ImUikitStatelessWidget {
  final String faceUrl;
  final String nickName;
  final ImMessage? lastMsg;
  final int unreadCount;
  final bool isPined;
  final List<ImGroupAtInfo?> groupAtInfoList;
  final String? draftText;
  final int? draftTimestamp;
  final bool isDisturb;
  final LastMessageBuilder? lastMessageBuilder;
  final ImUserStatus? onlineStatus;
  final int? convType;
  final bool isCurrent;

  ImUikitConversationItem({
    super.key,
    required this.faceUrl,
    required this.nickName,
    required this.lastMsg,
    this.onlineStatus,
    required this.isPined,
    this.isCurrent = false,
    required this.unreadCount,
    required this.groupAtInfoList,
    required this.isDisturb,
    this.draftText,
    this.draftTimestamp,
    this.lastMessageBuilder,
    this.convType,
  });

  Widget _getShowMsgWidget(BuildContext context) {
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    if (lastMsg != null &&
        lastMessageBuilder != null &&
        lastMessageBuilder!(lastMsg, groupAtInfoList) != null) {
      return lastMessageBuilder!(lastMsg, groupAtInfoList)!;
    }

    if (lastMsg != null || (draftText != null && draftText != "")) {
      return ImUikitLastMsg(
        fontSize: isDesktopScreen ? 12 : 14,
        groupAtInfoList: groupAtInfoList,
        lastMsg: lastMsg,
        isDisturb: isDisturb,
        unreadCount: unreadCount,
        context: context,
        draftText: draftText ?? "",
      );
    }

    return Container(height: 0);
  }

  bool isHaveSecondLine() {
    return (draftText != null && draftText != "") || (lastMsg != null);
  }

  Widget _getTimeStringForChatWidget(BuildContext context, UiTheme theme) {
    try {
      if (draftTimestamp != null && draftTimestamp != 0) {
        return Text(
          TimeAgo().getTimeStringForChat(draftTimestamp as int) ?? "",
          style: TextStyle(
            fontSize: 12,
            color: theme.conversationItemTitmeTextColor,
          ),
        );
      } else if (lastMsg != null) {
        return Text(
          TimeAgo().getTimeStringForChat(lastMsg!.timestamp as int) ?? "",
          style: TextStyle(
            fontSize: 11,
            color: theme.conversationItemTitmeTextColor,
          ),
        );
      }
    } catch (err) {}

    return Container();
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    return Container(
      padding: const EdgeInsets.only(top: 6, bottom: 6, left: 16, right: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color:
                theme.conversationItemBorderColor ??
                CommonColor.weakDividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.only(top: 0, bottom: 2, right: 0),
            child: SizedBox(
              width: isDesktopScreen ? 40 : 44,
              height: isDesktopScreen ? 40 : 44,
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  Avatar(
                    onlineStatus: onlineStatus,
                    faceUrl: faceUrl,
                    showName: nickName,
                    type: convType,
                  ),
                  if (unreadCount != 0)
                    Positioned(
                      top: isDisturb ? -2.5 : -4.5,
                      right: isDisturb ? -2.5 : -4.5,
                      child: UnconstrainedBox(
                        child: UnreadMessage(
                          width: isDisturb ? 10 : 18,
                          height: isDisturb ? 10 : 18,
                          unreadCount: isDisturb ? 0 : unreadCount,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 60,
              margin: EdgeInsets.only(left: isDesktopScreen ? 10 : 12),
              padding: const EdgeInsets.only(top: 0, bottom: 0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          nickName,
                          softWrap: true,
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(
                            height: 1,
                            color: theme.conversationItemTitleTextColor,
                            fontSize: isDesktopScreen ? 14 : 18,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      _getTimeStringForChatWidget(context, theme),
                    ],
                  ),
                  if (isHaveSecondLine()) const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: _getShowMsgWidget(context)),
                      if (isDisturb)
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: Icon(
                            Icons.notifications_off,
                            color:
                                theme.conversationItemNoNotificationIconColor,
                            size: isDesktopScreen ? 14 : 16.0,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
