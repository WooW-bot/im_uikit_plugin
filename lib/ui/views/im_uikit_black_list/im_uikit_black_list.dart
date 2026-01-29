import 'package:flutter/material.dart';
import 'package:flutter_slidable_plus_plus/flutter_slidable_plus_plus.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/block_list_life_cycle.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_friendship_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme_view_model.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

typedef BlackListItemBuilder =
    Widget Function(BuildContext context, ImFriendInfo friendInfo);

class ImUikitBlackList extends StatefulWidget {
  final void Function(ImFriendInfo friendInfo)? onTapItem;
  final Widget Function(BuildContext context)? emptyBuilder;
  final BlackListItemBuilder? itemBuilder;

  /// The life cycle hooks for block list business logic
  final BlockListLifeCycle? lifeCycle;

  const ImUikitBlackList({
    super.key,
    this.onTapItem,
    this.emptyBuilder,
    this.itemBuilder,
    this.lifeCycle,
  });

  @override
  State<StatefulWidget> createState() => _ImUikitBlackListState();
}

class _ImUikitBlackListState extends ImUikitState<ImUikitBlackList> {
  final UiFriendshipViewModel _friendshipViewModel =
      serviceLocator<UiFriendshipViewModel>();

  _getShowName(ImFriendInfo item) {
    final friendRemark = item.remark ?? "";
    final nickName = item.userProfile?.nickName ?? "";
    final userID = item.toId;
    final showName = nickName != "" ? nickName : userID;
    return friendRemark != "" ? friendRemark : showName;
  }

  Widget _itemBuilder(BuildContext context, ImFriendInfo friendInfo) {
    final theme = Provider.of<UiThemeViewModel>(context).theme;
    final showName = _getShowName(friendInfo);
    final faceUrl = friendInfo.userProfile?.faceUrl ?? "";
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;

    Widget itemWidget() {
      return Material(
        color: theme.wideBackgroundColor,
        child: InkWell(
          onTap: () {
            if (widget.onTapItem != null) {
              widget.onTapItem!(friendInfo);
            }
          },
          child: Container(
            padding: const EdgeInsets.only(top: 10, left: 16, right: 16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: theme.weakDividerColor ?? CommonColor.weakDividerColor,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 12),
                  margin: const EdgeInsets.only(right: 12),
                  child: SizedBox(
                    height: isDesktopScreen ? 30 : 40,
                    width: isDesktopScreen ? 30 : 40,
                    child: Avatar(faceUrl: faceUrl, showName: showName),
                  ),
                ),
                Expanded(
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(top: 10, bottom: 20),
                    child: Text(
                      showName,
                      style: TextStyle(
                        color: theme.black,
                        fontSize: isDesktopScreen ? 14 : 18,
                      ),
                    ),
                  ),
                ),
                if (isDesktopScreen)
                  OutlinedButton(
                    onPressed: () {
                      _friendshipViewModel.deleteFromBlockList([
                        friendInfo.toId,
                      ]);
                    },
                    child: Text(
                      TIM_t("移出黑名单"),
                      style: TextStyle(color: theme.primaryColor),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return UikitScreenUtils.getDeviceWidget(
      context: context,
      desktopWidget: itemWidget(),
      defaultWidget: Slidable(
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          children: [
            SlidableAction(
              onPressed: (context) async {
                await _friendshipViewModel.deleteFromBlockList([
                  friendInfo.toId,
                ]);
              },
              backgroundColor: theme.cautionColor ?? CommonColor.cautionColor,
              foregroundColor: theme.white,
              label: TIM_t("删除"),
              autoClose: true,
            ),
          ],
        ),
        child: itemWidget(),
      ),
    );
  }

  BlackListItemBuilder _getItemBuilder() {
    return widget.itemBuilder ?? _itemBuilder;
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return MultiProvider(
      providers: [ChangeNotifierProvider.value(value: _friendshipViewModel)],
      builder: (BuildContext context, Widget? w) {
        final model = Provider.of<UiFriendshipViewModel>(context);
        model.blockListLifeCycle = widget.lifeCycle;
        final blockList = model.blockList;
        if (blockList.isNotEmpty) {
          return ListView.builder(
            shrinkWrap: true,
            itemCount: blockList.length,
            itemBuilder: (context, index) {
              final friendInfo = blockList[index];
              final itemBuilder = _getItemBuilder();
              return itemBuilder(context, friendInfo);
            },
          );
        }

        if (widget.emptyBuilder != null) {
          return widget.emptyBuilder!(context);
        }

        return Container();
      },
    );
  }
}
