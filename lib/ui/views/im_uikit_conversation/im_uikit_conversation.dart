import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_easyrefresh/easy_refresh.dart';
import 'package:flutter_slidable_plus_plus/flutter_slidable_plus_plus.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/models/im_user_status.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/conversation_life_cycle.dart';
import 'package:im_uikit_plugin/business_logic/listener_model/ui_group_listener_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_conversation_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_friendship_view_model.dart';
import 'package:im_uikit_plugin/data_services/core/im_uikit_wide_modal_operation_key.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme_view_model.dart';
import 'package:im_uikit_plugin/ui/controller/im_uikit_conversation_controller.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_conversation/im_uikit_conversation_item.dart';
import 'package:im_uikit_plugin/ui/widgets/column_menu.dart';
import 'package:im_uikit_plugin/ui/widgets/customize_ball_pulse_header.dart';
import 'package:im_uikit_plugin/ui/widgets/wide_popup.dart';
import 'package:provider/provider.dart';
import 'package:scroll_to_index/scroll_to_index.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

typedef ConversationItemBuilder =
    Widget Function(
      ImConversation conversationItem, [
      ImUserStatus? onlineStatus,
    ]);

typedef ConversationItemSlideBuilder =
    List<ConversationItemSlidePanel> Function(ImConversation conversationItem);

typedef ConversationItemSecondaryMenuBuilder =
    Widget Function(ImConversation conversationItem, VoidCallback onClose);

class ImUikitConversation extends StatefulWidget {
  /// the callback after clicking conversation item
  final ValueChanged<ImConversation>? onTapItem;

  /// conversation controller
  final ImUikitConversationController? controller;

  /// the builder for conversation item
  final ConversationItemBuilder? itemBuilder;

  /// the builder for Slidable item for each conversation item, shows on narrow screens.
  final ConversationItemSlideBuilder? itemSlideBuilder;

  /// the widget of secondary tap menu for each conversation item, shows on wide screens.
  final ConversationItemSecondaryMenuBuilder? itemSecondaryMenuBuilder;

  /// the widget shows when no conversation exists
  final Widget Function()? emptyBuilder;

  /// the filter for conversation
  final bool Function(ImConversation? conversation)? conversationCollector;

  /// the builder for the second line in each conservation item,
  /// usually shows the summary of the last message
  final LastMessageBuilder? lastMessageBuilder;

  /// The life cycle hooks for `TIMUIKitConversation`
  final ConversationLifeCycle? lifeCycle;

  /// Control if shows the online status for each user on its avatar.
  final bool isShowOnlineStatus;

  /// Control if shows the identifier that the conversation has a draft text, inputted in previous.
  final bool isShowDraft;

  const ImUikitConversation({
    super.key,
    this.lifeCycle,
    this.onTapItem,
    this.controller,
    this.itemSecondaryMenuBuilder,
    this.itemBuilder,
    this.isShowDraft = true,
    this.itemSlideBuilder,
    this.conversationCollector,
    this.emptyBuilder,
    this.lastMessageBuilder,
    this.isShowOnlineStatus = true,
  });

  @override
  State<StatefulWidget> createState() {
    return _ImUikitConversationState();
  }
}

class ConversationItemSlidePanel extends ImUikitStatelessWidget {
  ConversationItemSlidePanel({
    super.key,
    this.flex = 1,
    this.backgroundColor = Colors.white,
    this.foregroundColor,
    this.autoClose = true,
    required this.onPressed,
    this.icon,
    this.spacing = 4,
    this.label,
  }) : assert(flex > 0),
       assert(icon != null || label != null);

  /// {@macro slidable.actions.flex}
  final int flex;

  /// {@macro slidable.actions.backgroundColor}
  final Color backgroundColor;

  /// {@macro slidable.actions.foregroundColor}
  final Color? foregroundColor;

  /// {@macro slidable.actions.autoClose}
  final bool autoClose;

  /// {@macro slidable.actions.onPressed}
  final SlidableActionCallback? onPressed;

  /// An icon to display above the [label].
  final IconData? icon;

  /// The space between [icon] and [label] if both set.
  ///
  /// Defaults to 4.
  final double spacing;

  /// A label to display below the [icon].
  final String? label;

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return SlidableAction(
      onPressed: onPressed,
      flex: flex,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      autoClose: autoClose,
      label: label,
      spacing: spacing,
    );
  }
}

class _ImUikitConversationState extends ImUikitState<ImUikitConversation> {
  final UiConversationViewModel model =
      serviceLocator<UiConversationViewModel>();
  late ImUikitConversationController _ImUikitConversationController;
  final UiThemeViewModel themeViewModel = serviceLocator<UiThemeViewModel>();
  final UiFriendshipViewModel friendShipViewModel =
      serviceLocator<UiFriendshipViewModel>();
  final UiGroupListenerModel groupListenerModel =
      serviceLocator<UiGroupListenerModel>();
  late AutoScrollController _autoScrollController;

  @override
  void initState() {
    super.initState();
    final controller = getController();
    _ImUikitConversationController = controller;
    _ImUikitConversationController.model = model;
    _autoScrollController = AutoScrollController();
  }

  ImUikitConversationController getController() {
    return widget.controller ?? ImUikitConversationController();
  }

  void onTapConvItem(ImConversation conversation) {
    if (widget.onTapItem != null) {
      widget.onTapItem!(conversation);
    }
    model.setSelectedConversation(conversation);
  }

  _clearHistory(ImConversation conversationItem) {
    _ImUikitConversationController.clearHistoryMessage(
      conversation: conversationItem,
    );
  }

  _pinConversation(ImConversation conversation) {
    _ImUikitConversationController.pinConversation(
      conversationID: conversation.conversationID,
      isPinned: !conversation.isPinned!,
    );
  }

  _deleteConversation(ImConversation conversation) {
    _ImUikitConversationController.deleteConversation(
      conversationID: conversation.conversationID,
    );
  }

  List<ImConversation?> getFilteredConversation() {
    List<ImConversation?> filteredConversationList = model.conversationList
        .where(
          (element) => (element?.groupID != null || element?.userID != null),
        )
        .toList();
    if (widget.conversationCollector != null) {
      filteredConversationList = filteredConversationList
          .where(widget.conversationCollector!)
          .toList();
    }
    return filteredConversationList;
  }

  _onScrollToConversation(String conversationID) {
    final msgList = getFilteredConversation();
    bool isFound = false;
    int targetIndex = 1;
    for (int i = msgList.length - 1; i >= 0; i--) {
      final currentConversation = msgList[i];
      if (currentConversation?.conversationID == conversationID) {
        isFound = true;
        targetIndex = i;
        break;
      }
    }

    if (isFound) {
      _autoScrollController.scrollToIndex(
        targetIndex,
        preferPosition: AutoScrollPosition.begin,
      );
    }
  }

  Widget _defaultSecondaryMenu(
    ImConversation conversationItem,
    VoidCallback onClose,
  ) {
    return UikitColumnMenu(
      data: [
        if (!PlatformUtils().isWeb)
          ColumnMenuItem(
            label: TIM_t("清除消息"),
            icon: const Icon(Icons.clear_all, size: 16),
            onClick: () {
              onClose();
              _clearHistory(conversationItem);
            },
          ),
        ColumnMenuItem(
          label: conversationItem.isPinned! ? TIM_t("取消置顶") : TIM_t("置顶"),
          icon: Icon(
            conversationItem.isPinned!
                ? Icons.vertical_align_bottom
                : Icons.vertical_align_top,
            size: 16,
          ),
          onClick: () {
            onClose();
            _pinConversation(conversationItem);
          },
        ),
        ColumnMenuItem(
          label: TIM_t("删除会话"),
          icon: const Icon(Icons.delete_outline, size: 16),
          onClick: () {
            onClose();
            _deleteConversation(conversationItem);
          },
        ),
      ],
    );
  }

  List<ConversationItemSlidePanel> _defaultSlideBuilder(
    ImConversation conversationItem,
  ) {
    final theme = themeViewModel.theme;
    return [
      if (!PlatformUtils().isWeb)
        ConversationItemSlidePanel(
          onPressed: (context) {
            _clearHistory(conversationItem);
          },
          backgroundColor:
              theme.conversationItemSliderClearBgColor ??
              CommonColor.primaryColor,
          foregroundColor: theme.conversationItemSliderTextColor,
          label: TIM_t("清除"),
          spacing: 0,
          autoClose: true,
        ),
      ConversationItemSlidePanel(
        onPressed: (context) {
          _pinConversation(conversationItem);
        },
        backgroundColor:
            theme.conversationItemSliderPinBgColor ?? CommonColor.infoColor,
        foregroundColor: theme.conversationItemSliderTextColor,
        label: conversationItem.isPinned! ? TIM_t("取消置顶") : TIM_t("置顶"),
      ),
      ConversationItemSlidePanel(
        onPressed: (context) {
          _deleteConversation(conversationItem);
        },
        backgroundColor:
            theme.conversationItemSliderDeleteBgColor ?? Colors.red,
        foregroundColor: theme.conversationItemSliderTextColor,
        label: TIM_t("删除"),
      ),
    ];
  }

  Widget _getSecondaryMenu(ImConversation conversation, VoidCallback onClose) {
    if (widget.itemSecondaryMenuBuilder != null) {
      return widget.itemSecondaryMenuBuilder!(conversation, onClose);
    }
    return _defaultSecondaryMenu(conversation, onClose);
  }

  ConversationItemSlideBuilder _getSlideBuilder() {
    return widget.itemSlideBuilder ?? _defaultSlideBuilder;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final theme = value.theme;
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: model),
        ChangeNotifierProvider.value(value: friendShipViewModel),
        ChangeNotifierProvider.value(value: groupListenerModel),
      ],
      builder: (BuildContext context, Widget? w) {
        final _model = Provider.of<UiConversationViewModel>(context);
        bool haveMoreData = _model.haveMoreData;
        final _friendShipViewModel = Provider.of<UiFriendshipViewModel>(
          context,
        );
        _model.lifeCycle = widget.lifeCycle;

        final UiGroupListenerModel groupListenerModel =
            Provider.of<UiGroupListenerModel>(context, listen: true);
        final NeedUpdate? needUpdate = groupListenerModel.needUpdate;
        if (needUpdate != null) {
          groupListenerModel.needUpdate = null;
          if (needUpdate.updateType == UpdateType.groupDismissed) {
            onImCallback(
              ImUikitCallback(
                type: CallbackType.info,
                infoRecommendText: "${needUpdate!.extraData}${TIM_t("已解散")}",
                infoCode: 6661402,
              ),
            );
          } else if (needUpdate.updateType == UpdateType.kickedFromGroup) {
            onImCallback(
              ImUikitCallback(
                type: CallbackType.info,
                infoRecommendText: "${TIM_t("您已被踢出")}${needUpdate!.extraData}",
                infoCode: 6661402,
              ),
            );
          }
        }

        List<ImConversation?> filteredConversationList =
            getFilteredConversation();

        if (CommonUtils.checkString(_model.scrollToConversation) != null) {
          _onScrollToConversation(_model.scrollToConversation!);
          _model.clearScrollToConversation();
        }

        Widget conversationList() {
          return filteredConversationList.isNotEmpty
              ? ListView.builder(
                  controller: _autoScrollController,
                  shrinkWrap: true,
                  itemCount: filteredConversationList.length,
                  itemBuilder: (context, index) {
                    if (index == filteredConversationList.length - 1) {
                      if (haveMoreData) {
                        _ImUikitConversationController.loadData();
                      }
                    }

                    final conversationItem = filteredConversationList[index];

                    final ImUserStatus? onlineStatus = _friendShipViewModel
                        .userStatusList
                        .firstWhere(
                          (item) => item.userID == conversationItem?.userID,
                          orElse: () => ImUserStatus(statusType: 0),
                        );

                    if (widget.itemBuilder != null) {
                      return widget.itemBuilder!(
                        conversationItem!,
                        onlineStatus,
                      );
                    }

                    final slideChildren = _getSlideBuilder()(conversationItem!);

                    final isCurrent =
                        conversationItem.conversationID ==
                        model.selectedConversation?.conversationID;

                    final isPined = conversationItem.isPinned ?? false;

                    Widget conversationLineItem() {
                      return Material(
                        color: (isCurrent && isDesktopScreen)
                            ? theme.conversationItemChooseBgColor
                            : isPined
                            ? theme.conversationItemPinedBgColor
                            : theme.conversationItemBgColor,
                        child: GestureDetector(
                          child: ImUikitConversationItem(
                            isCurrent: isCurrent,
                            lastMessageBuilder: widget.lastMessageBuilder,
                            faceUrl: conversationItem.faceUrl ?? "",
                            nickName: conversationItem.showName ?? "",
                            isDisturb: (conversationItem.groupType == "Meeting"
                                ? false
                                : conversationItem.recvOpt != 0),
                            lastMsg: conversationItem.lastMessage,
                            isPined: isPined,
                            groupAtInfoList:
                                conversationItem.groupAtInfoList ?? [],
                            unreadCount: conversationItem.unreadCount ?? 0,
                            draftText: conversationItem.draftText,
                            onlineStatus:
                                (widget.isShowOnlineStatus &&
                                    conversationItem.userID != null &&
                                    conversationItem.userID!.isNotEmpty)
                                ? onlineStatus
                                : null,
                            draftTimestamp: conversationItem.draftTimestamp,
                            convType: conversationItem.type,
                          ),
                          onTap: () => onTapConvItem(conversationItem),
                        ),
                      );
                    }

                    return UikitScreenUtils.getDeviceWidget(
                      context: context,
                      desktopWidget: AutoScrollTag(
                        key: ValueKey(conversationItem.conversationID),
                        controller: _autoScrollController,
                        index: index,
                        child: InkWell(
                          onSecondaryTapDown: (details) {
                            UikitWidePopup.showPopupWindow(
                              operationKey: UikitWideModalOperationKey
                                  .conversationSecondaryMenu,
                              isDarkBackground: false,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(4),
                              ),
                              context: context,
                              offset: Offset(
                                min(
                                  details.globalPosition.dx,
                                  MediaQuery.of(context).size.width - 80,
                                ),
                                min(
                                  details.globalPosition.dy,
                                  MediaQuery.of(context).size.height - 130,
                                ),
                              ),
                              child: (onClose) =>
                                  _getSecondaryMenu(conversationItem, onClose),
                            );
                          },
                          child: conversationLineItem(),
                        ),
                      ),
                      defaultWidget: AutoScrollTag(
                        key: ValueKey(conversationItem.conversationID),
                        controller: _autoScrollController,
                        index: index,
                        child: Slidable(
                          groupTag: 'conversation-list',
                          child: conversationLineItem(),
                          endActionPane: ActionPane(
                            extentRatio: slideChildren.length > 2 ? 0.77 : 0.5,
                            motion: const DrawerMotion(),
                            children: slideChildren,
                          ),
                        ),
                      ),
                    );
                  },
                )
              : (widget.emptyBuilder != null
                    ? widget.emptyBuilder!()
                    : Container());
        }

        return UikitScreenUtils.getDeviceWidget(
          context: context,
          defaultWidget: SlidableAutoCloseBehavior(
            child: EasyRefresh(
              header: CustomizeBallPulseHeader(color: theme.primaryColor),
              onRefresh: () async {
                model.refresh();
              },
              child: conversationList(),
            ),
          ),
          desktopWidget: Scrollbar(
            controller: _autoScrollController,
            child: conversationList(),
          ),
        );
      },
    );
  }
}
