// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_friendship_listener.dart';
import 'package:im_sdk_plugin/listener/im_group_listener.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/data_services/friendship/friendship_services.dart';
import 'package:im_uikit_plugin/data_services/group/group_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_app_bar/im_uikit_appbar_title.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';
import 'package:tuple/tuple.dart';

class ImUikitAppBar extends StatefulWidget implements PreferredSizeWidget {
  /// Appbar config
  final AppBar? config;

  /// Allow show conversation total unread count
  final bool showTotalUnReadCount;

  /// Conversation id
  final String conversationID;

  /// conversation name
  final String conversationShowName;

  /// If allow update the conversation show name automatically.
  final bool isConversationShowNameFixed;

  final bool showC2cMessageEditStatus;

  final GestureTapDownCallback? onClickTitle;

  const ImUikitAppBar({
    super.key,
    this.config,
    this.isConversationShowNameFixed = false,
    this.showTotalUnReadCount = true,
    this.conversationID = "",
    this.conversationShowName = "",
    this.showC2cMessageEditStatus = true,
    this.onClickTitle,
  });

  @override
  Size get preferredSize =>
      config?.preferredSize ?? const Size.fromHeight(56.0);

  @override
  State<StatefulWidget> createState() => _ImUikitAppBarState();
}

class _ImUikitAppBarState extends ImUikitState<ImUikitAppBar> {
  final FriendshipServices _friendshipServices =
      serviceLocator<FriendshipServices>();
  final GroupServices _groupServices = serviceLocator<GroupServices>();

  ImFriendshipListener? _friendshipListener;
  ImGroupListener? _groupListener;

  String _conversationShowName = "";

  _addConversationShowNameListener() {
    _friendshipListener = ImFriendshipListener(
      onFriendInfoChanged: (infoList) {
        try {
          final changedInfo = infoList.firstWhere(
            (element) => element.toId == widget.conversationID,
          );
          if (changedInfo.remark != null && changedInfo.remark!.isNotEmpty) {
            _conversationShowName = changedInfo.remark!;
            setState(() {});
          } else {
            _conversationShowName =
                (changedInfo.userProfile?.nickName ??
                    changedInfo.userProfile?.userId) ??
                "";
          }
          // ignore: empty_catches
        } catch (e) {}
      },
    );
    if (_friendshipListener != null) {
      _friendshipServices.setFriendListener(_friendshipListener!);
    }
  }

  _addGroupListener() {
    _groupListener = ImGroupListener(
      onGroupInfoChanged: (groupID, changeInfos) {
        try {
          if (groupID == widget.conversationID) {
            final groupNameChangeInfo = changeInfos.firstWhere(
              (element) => GroupChangeInfoType.name.isMe(element.type),
            );
            if (groupNameChangeInfo.value != null) {
              _conversationShowName = groupNameChangeInfo.value!;
              setState(() {});
            }
          }
          // ignore: empty_catches
        } catch (e) {}
      },
    );
    if (_groupListener != null) {
      _groupServices.setGroupListener(_groupListener!);
    }
  }

  String _getTotalUnReadCount(int unreadCount) {
    return unreadCount < 99 ? unreadCount.toString() : "99";
  }

  @override
  void initState() {
    super.initState();
    _conversationShowName = widget.conversationShowName;
    if (!widget.isConversationShowNameFixed) {
      _addConversationShowNameListener();
      _addGroupListener();
    }
  }

  @override
  void dispose() {
    super.dispose();
    if (!widget.isConversationShowNameFixed) {
      _groupServices.setGroupListener(null);
      _friendshipServices.setFriendListener(null);
    }
  }

  @override
  void didUpdateWidget(ImUikitAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.conversationShowName != widget.conversationShowName) {
      if (widget.conversationShowName.isNotEmpty) {
        setState(() {
          _conversationShowName = widget.conversationShowName;
        });
      } else {
        updateTitleFuture();
      }
    }
  }

  void updateTitleFuture() async {
    try {
      final res = await _friendshipServices.getFriendsInfo(
        userIDList: [widget.conversationID],
      );
      if (res != null && res.isNotEmpty && res.first.resultCode == 0) {
        setState(() {
          _conversationShowName =
              res.first.friendInfo?.userProfile?.nickName ??
              res.first.friendInfo?.userProfile?.userId ??
              "";
        });
      }
      // ignore: empty_catches
    } catch (e) {}
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    final setAppbar = widget.config;
    final UiChatSeparateViewModel chatVM = Provider.of<UiChatSeparateViewModel>(
      context,
    );
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    return AppBar(
      backgroundColor:
          setAppbar?.backgroundColor ??
          theme.chatHeaderBgColor ??
          theme.appbarBgColor ??
          theme.primaryColor,
      actionsIconTheme: setAppbar?.actionsIconTheme,
      foregroundColor: setAppbar?.foregroundColor,
      elevation: setAppbar?.elevation ?? (isDesktopScreen ? 0 : 1),
      bottom: setAppbar?.bottom,
      bottomOpacity: setAppbar?.bottomOpacity ?? 1.0,
      titleSpacing: setAppbar?.titleSpacing,
      automaticallyImplyLeading: setAppbar?.automaticallyImplyLeading ?? false,
      shadowColor: setAppbar?.shadowColor ?? theme.weakDividerColor,
      excludeHeaderSemantics: setAppbar?.excludeHeaderSemantics ?? false,
      toolbarHeight: setAppbar?.toolbarHeight,
      titleTextStyle: setAppbar?.titleTextStyle,
      toolbarOpacity: setAppbar?.toolbarOpacity ?? 1.0,
      toolbarTextStyle: setAppbar?.toolbarTextStyle,

      // textTheme: setAppbar?.textTheme,
      iconTheme:
          setAppbar?.iconTheme ?? const IconThemeData(color: Colors.white),
      title: ImUikitAppBarTitle(
        title: setAppbar?.title,
        onClick: widget.onClickTitle,
        textStyle: TextStyle(
          color: theme.appbarTextColor ?? hexToColor("010000"),
          fontSize: 16,
        ),
        conversationShowName: _conversationShowName,
        showC2cMessageEditStatus: widget.showC2cMessageEditStatus,
        fromUser: widget.conversationID,
      ),
      centerTitle: setAppbar?.centerTitle ?? (isDesktopScreen ? false : true),
      leadingWidth: setAppbar?.leadingWidth ?? (isDesktopScreen ? 8 : 70),
      leading: Selector<UiChatGlobalModel, Tuple2<bool, int>>(
        builder: (context, data, _) {
          final isMultiSelect = data.item1;
          final unReadCount = data.item2;
          return (!isDesktopScreen && isMultiSelect)
              ? TextButton(
                  onPressed: () {
                    chatVM.updateMultiSelectStatus(false);
                  },
                  child: Text(
                    TIM_t('取消'),
                    style: TextStyle(
                      color: theme.appbarTextColor ?? hexToColor("010000"),
                      fontSize: 16,
                    ),
                  ),
                )
              : setAppbar?.leading ??
                    (isDesktopScreen
                        ? Container()
                        : Row(
                            children: [
                              IconButton(
                                padding: const EdgeInsets.only(left: 16),
                                constraints: const BoxConstraints(),
                                icon: Icon(
                                  Icons.arrow_back_ios,
                                  color: hexToColor("010000"),
                                  size: 17,
                                ),
                                onPressed: () async {
                                  chatVM.repliedMessage = null;
                                  Navigator.pop(context);
                                },
                              ),
                              if (widget.showTotalUnReadCount &&
                                  unReadCount > 0)
                                Container(
                                  width: 22,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: theme.cautionColor,
                                  ),
                                  child: Text(
                                    _getTotalUnReadCount(unReadCount),
                                  ),
                                ),
                            ],
                          ));
        },
        shouldRebuild: (prev, next) =>
            prev.item1 != next.item1 || prev.item2 != next.item2,
        selector: (_, model) =>
            Tuple2(chatVM.isMultiSelect, model.totalUnReadCount),
      ),
      actions: setAppbar?.actions,
    );
  }
}
