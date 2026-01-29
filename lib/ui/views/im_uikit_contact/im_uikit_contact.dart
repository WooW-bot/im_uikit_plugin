import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/friend_list_life_cycle.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_friendship_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/widgets/contact_list.dart';
import 'package:provider/provider.dart';

class ImUikitContact extends StatefulWidget {
  /// the callback after clicking contact item
  final void Function(ImFriendInfo item)? onTapItem;

  /// the list on top
  final List<TopListItem>? topList;

  /// the builder for the list on top
  final Widget? Function(TopListItem item)? topListItemBuilder;

  /// The widget shows when no contacts exists.
  final Widget Function(BuildContext context)? emptyBuilder;

  /// the life cycle hooks for friend list or contacts list business logic
  final FriendListLifeCycle? lifeCycle;

  /// Control if shows the online status for each user on its avatar.
  final bool isShowOnlineStatus;

  const ImUikitContact({
    Key? key,
    this.onTapItem,
    this.lifeCycle,
    this.topList,
    this.topListItemBuilder,
    this.emptyBuilder,
    this.isShowOnlineStatus = true,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => _ImUikitContactState();
}

class _ImUikitContactState extends ImUikitState<ImUikitContact> {
  final UiFriendshipViewModel model = serviceLocator<UiFriendshipViewModel>();
  String currentItem = "";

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
      providers: [ChangeNotifierProvider.value(value: model)],
      builder: (context, w) {
        final model = Provider.of<UiFriendshipViewModel>(context);
        model.contactListLifeCycle = widget.lifeCycle;
        final memberList = model.friendList ?? [];

        return ContactList(
          currentItem: currentItem,
          emptyBuilder: widget.emptyBuilder,
          isShowOnlineStatus: widget.isShowOnlineStatus,
          contactList: memberList,
          onTapItem: (item) {
            if (isDesktopScreen) {
              setState(() {
                currentItem = item.toId;
              });
            }
            if (widget.onTapItem != null) {
              widget.onTapItem!(item);
            }
          },
          bgColor: isDesktopScreen ? theme.wideBackgroundColor : null,
          topList: widget.topList,
          topListItemBuilder: widget.topListItemBuilder,
        );
      },
    );
  }
}
