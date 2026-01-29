import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_list/im_uikit_tongue/im_uikit_tongue_item.dart';

enum MessageListTongueType {
  none,
  toLatest,
  showUnread,
  atMe,
  showPrevious,
  atAll,
}

typedef TongueItemBuilder =
    Widget Function(
      VoidCallback onClick,
      MessageListTongueType valueType,
      int unreadCount,
    );

class ImUikitHistoryMessageListTongue extends ImUikitStatelessWidget {
  /// the value type currently
  final MessageListTongueType valueType;

  /// the callback after clicking
  final VoidCallback onClick;

  /// unread amount currently
  final int unreadCount;

  /// the builder for tongue item
  final TongueItemBuilder? tongueItemBuilder;

  /// total amount of messages at me
  final String atNum;

  final int previousCount;

  ImUikitHistoryMessageListTongue({
    super.key,
    required this.valueType,
    required this.onClick,
    required this.previousCount,
    required this.unreadCount,
    this.tongueItemBuilder,
    this.atNum = "",
  });

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    late Widget tongueItem;
    if (tongueItemBuilder != null) {
      tongueItem = tongueItemBuilder!(onClick, valueType, unreadCount);
    } else {
      tongueItem = ImUikitTongueItem(
        onClick: onClick,
        unreadCount: unreadCount,
        valueType: valueType,
        atNum: atNum,
        previousCount: previousCount,
      );
    }
    return valueType != MessageListTongueType.none ? tongueItem : Container();
  }
}
