import 'package:azlistview_all_platforms/azlistview_all_platforms.dart';
import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/listener_model/ui_group_listener_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_friendship_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme_view_model.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';
import 'package:im_uikit_plugin/ui/widgets/az_list_view.dart';
import 'package:lpinyin/lpinyin.dart';
import 'package:provider/provider.dart';

typedef GroupItemBuilder =
    Widget Function(BuildContext context, ImGroupInfo groupInfo);

class TIMUIKitGroup extends StatefulWidget {
  final void Function(ImGroupInfo groupInfo, ImConversation conversation)?
  onTapItem;
  final Widget Function(BuildContext context)? emptyBuilder;
  final GroupItemBuilder? itemBuilder;

  /// the filter for group conversation
  final bool Function(ImGroupInfo? groupInfo)? groupCollector;

  const TIMUIKitGroup({
    super.key,
    this.onTapItem,
    this.emptyBuilder,
    this.itemBuilder,
    this.groupCollector,
  });

  @override
  State<StatefulWidget> createState() => _TIMUIKitGroupState();
}

class _TIMUIKitGroupState extends ImUikitState<TIMUIKitGroup> {
  final UiFriendshipViewModel _friendshipViewModel =
      serviceLocator<UiFriendshipViewModel>();
  final UiGroupListenerModel _groupListenerModel =
      serviceLocator<UiGroupListenerModel>();

  List<ISuspensionBeanImpl<ImGroupInfo>> _getShowList(
    List<ImGroupInfo> groupList,
  ) {
    final List<ISuspensionBeanImpl<ImGroupInfo>> showList = List.empty(
      growable: true,
    );
    for (var i = 0; i < groupList.length; i++) {
      final item = groupList[i];

      final showName = item.groupName ?? item.groupID;
      String pinyin = PinyinHelper.getPinyinE(showName);
      String tag = pinyin.substring(0, 1).toUpperCase();
      if (RegExp("[A-Z]").hasMatch(tag)) {
        showList.add(ISuspensionBeanImpl(memberInfo: item, tagIndex: tag));
      } else {
        showList.add(ISuspensionBeanImpl(memberInfo: item, tagIndex: "#"));
      }
    }

    SuspensionUtil.sortListBySuspensionTag(showList);

    return showList;
  }

  Widget _itemBuilder(BuildContext context, ImGroupInfo groupInfo) {
    final theme = Provider.of<UiThemeViewModel>(context).theme;
    final showName = groupInfo.groupName ?? groupInfo.groupID;
    final faceUrl = groupInfo.faceUrl ?? "";
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.weakDividerColor ?? CommonColor.weakDividerColor,
          ),
        ),
      ),
      child: Material(
        color: isDesktopScreen ? theme.wideBackgroundColor : null,
        child: InkWell(
          onTap: (() async {
            if (widget.onTapItem != null) {
              ImConversation conversation = ImConversation(
                conversationID: "group_${groupInfo.groupID}",
                groupID: groupInfo.groupID,
                type: 2,
                showName: groupInfo.groupName,
                groupType: groupInfo.groupType,
                faceUrl: groupInfo.faceUrl,
              );
              final res = await ImSDKPlugin.imManager
                  .getConversationManager()
                  .getConversation(
                    conversationID: "group_${groupInfo.groupID}",
                  );
              if (res.code == 0 && res.data != null) {
                conversation = res.data!;
              }
              widget.onTapItem!(groupInfo, conversation);
            }
          }),
          child: Container(
            padding: const EdgeInsets.only(top: 10, left: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 12),
                  margin: const EdgeInsets.only(right: 12),
                  child: SizedBox(
                    height: isDesktopScreen ? 30 : 40,
                    width: isDesktopScreen ? 30 : 40,
                    child: Avatar(
                      faceUrl: faceUrl,
                      showName: showName,
                      type: 2,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(top: 10, bottom: 20),
                    child: Text(
                      showName,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: isDesktopScreen ? 14 : 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  GroupItemBuilder _getItemBuilder() {
    return widget.itemBuilder ?? _itemBuilder;
  }

  @override
  void initState() {
    super.initState();
    _friendshipViewModel.loadGroupListData();
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _friendshipViewModel),
        ChangeNotifierProvider.value(value: _groupListenerModel),
        ChangeNotifierProvider.value(value: serviceLocator<UiThemeViewModel>()),
      ],
      builder: (BuildContext context, Widget? w) {
        final NeedUpdate? needUpdate = Provider.of<UiGroupListenerModel>(
          context,
        ).needUpdate;
        if (needUpdate != null) {
          _groupListenerModel.needUpdate = null;
          switch (needUpdate.updateType) {
            case UpdateType.groupInfo:
              Provider.of<UiFriendshipViewModel>(context).loadGroupListData();
              break;
            case UpdateType.memberEnter:
            case UpdateType.memberLeave:
              Provider.of<UiFriendshipViewModel>(context).loadGroupListData();
              break;
            default:
              break;
          }
        }
        List<ImGroupInfo> groupList = Provider.of<UiFriendshipViewModel>(
          context,
        ).groupList;
        if (widget.groupCollector != null) {
          groupList = groupList.where(widget.groupCollector!).toList();
        }
        if (groupList.isNotEmpty) {
          final showList = _getShowList(groupList);
          return AZListViewContainer(
            isShowIndexBar: false,
            memberList: showList,
            itemBuilder: (context, index) {
              final groupInfo = showList[index].memberInfo;
              final itemBuilder = _getItemBuilder();
              return itemBuilder(context, groupInfo);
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
