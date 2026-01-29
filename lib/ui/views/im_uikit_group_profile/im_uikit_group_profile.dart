import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/group_profile_life_cycle.dart';
import 'package:im_uikit_plugin/business_logic/listener_model/ui_group_listener_model.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/group_profile_widget.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_ui_group_profile_widget.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_button_area.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_manage.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/widgets/im_uikit_group_notification.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

typedef GroupProfileBuilder =
    Widget Function(
      BuildContext context,
      ImGroupInfo groupInfo,
      List<ImGroupMemberFullInfo?> groupMemberList,
    );

class TIMUIKitGroupProfile extends StatefulWidget {
  /// Group ID
  final String groupID;
  final Color? backGroundColor;

  /// [Deprecated:] The builder for custom bottom operation area.
  /// [operationListBuilder] and [bottomOperationBuilder] merged into [builder], please use it instead.
  final Widget Function(
    BuildContext context,
    ImGroupInfo groupInfo,
    List<ImGroupMemberFullInfo?> groupMemberList,
  )?
  bottomOperationBuilder;

  /// [Deprecated:] The builder for custom bottom operation area.
  /// [operationListBuilder] and [bottomOperationBuilder] merged into [builder], please use it instead.
  final Widget Function(
    BuildContext context,
    ImGroupInfo groupInfo,
    List<ImGroupMemberFullInfo?> groupMemberList,
  )?
  operationListBuilder;

  /// [If you tend to customize the profile page, use [profileWidgetBuilder] with [profileWidgetsOrder] as priority.]
  /// The builder for each widgets in profile page,
  /// you can customize some of it by pass your own widget into here.
  /// Or, you can add your custom widget to the three custom widgets.
  final GroupProfileWidgetBuilder? profileWidgetBuilder;

  /// [If you tend to customize the profile page, use [profileWidgetBuilder] with [profileWidgetsOrder] as priority.]
  /// If the default widget order can not meet you needs,
  /// you may change the order by this array with widget enum.
  final List<GroupProfileWidgetEnum>? profileWidgetsOrder;

  /// The builder for the whole group profile page, you can use this to customize all the element here.
  /// Mentioned: If you use this builder, [profileWidgetBuilder] and [profileWidgetsOrder] will no longer works.
  final GroupProfileBuilder? builder;

  /// The life cycle hooks for group profile business logic.
  /// You have better to implement the `didLeaveGroup` in it.
  final GroupProfileLifeCycle? lifeCycle;

  /// The callback after user clicking a user,
  /// you may navigating to the specific profile page, or anywhere you want.
  final Function(
    ImGroupMemberFullInfo groupMemberFullInfo,
    TapDownDetails? tapDetails,
  )?
  onClickUser;

  const TIMUIKitGroupProfile({
    super.key,
    required this.groupID,
    this.backGroundColor,
    @Deprecated(
      "[operationListBuilder] and [bottomOperationBuilder] merged into [builder], please use it instead",
    )
    this.bottomOperationBuilder,
    @Deprecated(
      "[operationListBuilder] and [bottomOperationBuilder] merged into [builder], please use it instead",
    )
    this.operationListBuilder,
    this.builder,
    this.profileWidgetBuilder,
    this.onClickUser,
    this.profileWidgetsOrder,
    this.lifeCycle,
  });

  @override
  State<StatefulWidget> createState() => _TIMUIKitGroupProfileState();
}

class _TIMUIKitGroupProfileState extends ImUikitState<TIMUIKitGroupProfile> {
  bool isSingleUse = false;
  final model = UiGroupProfileModel();
  final UiGroupListenerModel groupListenerModel =
      serviceLocator<UiGroupListenerModel>();

  @override
  void initState() {
    super.initState();
    model.loadData(widget.groupID);
    model.onClickUser = widget.onClickUser;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TIMUIKitGroupProfile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.groupID != widget.groupID) {
      model.loadData(widget.groupID);
    }
  }

  final List<GroupProfileWidgetEnum> _defaultWidgetOrder = [
    GroupProfileWidgetEnum.detailCard,
    GroupProfileWidgetEnum.operationDivider,
    GroupProfileWidgetEnum.memberListTile,
    GroupProfileWidgetEnum.operationDivider,
    GroupProfileWidgetEnum.searchMessage,
    GroupProfileWidgetEnum.operationDivider,
    GroupProfileWidgetEnum.groupNotice,
    GroupProfileWidgetEnum.groupManage,
    GroupProfileWidgetEnum.groupJoiningModeBar,
    GroupProfileWidgetEnum.groupTypeBar,
    GroupProfileWidgetEnum.operationDivider,
    GroupProfileWidgetEnum.pinedConversationBar,
    GroupProfileWidgetEnum.muteGroupMessageBar,
    GroupProfileWidgetEnum.operationDivider,
    GroupProfileWidgetEnum.nameCardBar,
    GroupProfileWidgetEnum.operationDivider,
    GroupProfileWidgetEnum.buttonArea,
  ];

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue buildValue) {
    final UiTheme theme = buildValue.theme;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: model),
        ChangeNotifierProvider.value(value: groupListenerModel),
      ],
      builder: (context, w) {
        final model = Provider.of<UiGroupProfileModel>(context);
        model.lifeCycle = widget.lifeCycle;
        final ImGroupInfo? groupInfo = model.groupInfo;
        final memberList = model.groupMemberList;
        final isDesktopScreen =
            UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
        if (groupInfo == null) {
          return Center(
            child: LoadingAnimationWidget.staggeredDotsWave(
              color: theme.weakTextColor ?? Colors.grey,
              size: 48,
            ),
          );
        }

        final UiGroupListenerModel groupListenerModel =
            Provider.of<UiGroupListenerModel>(context);
        final NeedUpdate? needUpdate = groupListenerModel.needUpdate;
        if (needUpdate != null && needUpdate.groupID == widget.groupID) {
          groupListenerModel.needUpdate = null;
          switch (needUpdate.updateType) {
            case UpdateType.groupInfo:
              if (needUpdate.groupInfoSubType ==
                  GroupChangeInfoType.owner.value) {
                model.onOwnerChanged(needUpdate.ownerID);
              }

              model.loadGroupInfo(widget.groupID);
              break;
            case UpdateType.memberEnter:
              model.processGroupMemberListEnter(
                groupID: widget.groupID,
                memberList: needUpdate.extraData,
              );
              model.loadGroupInfo(widget.groupID);
              break;
            case UpdateType.memberLeave:
              model.processGroupMemberListLeave(
                groupID: widget.groupID,
                memberList: needUpdate.extraData,
              );
              model.loadGroupInfo(widget.groupID);
              break;
            default:
              break;
          }
        }

        final isGroupOwner = groupInfo.role == GroupMemberRoleType.owner.value;
        final isAdmin = groupInfo.role == GroupMemberRoleType.admin.value;

        Widget groupProfilePage({required Widget child}) {
          return SingleChildScrollView(
            child: Container(
              color:
                  widget.backGroundColor ??
                  (isDesktopScreen
                      ? theme.wideBackgroundColor
                      : theme.weakBackgroundColor),
              child: child,
            ),
          );
        }

        void toDefaultNoticePage() {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GroupProfileNotificationPage(
                model: model,
                notification: groupInfo.notification ?? "",
              ),
            ),
          );
        }

        void toDefaultManagePage() {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GroupProfileGroupManagePage(model: model),
            ),
          );
        }

        List<Widget> _renderWidgetsWithOrder(
          List<GroupProfileWidgetEnum> order,
        ) {
          final GroupProfileWidgetBuilder? customBuilder =
              widget.profileWidgetBuilder;
          return order.map((element) {
            switch (element) {
              case GroupProfileWidgetEnum.detailCard:
                return (customBuilder?.detailCard != null
                    ? customBuilder?.detailCard!(groupInfo, model.setGroupName)
                    : ImUikitGroupProfileWidget.detailCard(
                        isHavePermission: isAdmin || isGroupOwner,
                        groupInfo: groupInfo,
                      ))!;
              case GroupProfileWidgetEnum.memberListTile:
                return (customBuilder?.memberListTile != null
                    ? customBuilder?.memberListTile!(memberList)
                    : ImUikitGroupProfileWidget.memberTile())!;
              case GroupProfileWidgetEnum.groupNotice:
                return (customBuilder?.groupNotice != null
                    ? customBuilder?.groupNotice!(
                        groupInfo.notification ?? "",
                        toDefaultNoticePage,
                        model.setGroupNotification,
                      )
                    : ImUikitGroupProfileWidget.groupNotification(
                        isHavePermission: isAdmin || isGroupOwner,
                      ))!;
              case GroupProfileWidgetEnum.groupManage:
                if (isAdmin || isGroupOwner) {
                  return (customBuilder?.groupManage != null
                      ? customBuilder?.groupManage!(toDefaultManagePage)
                      : ImUikitGroupProfileWidget.groupManage())!;
                } else {
                  return Container();
                }
              case GroupProfileWidgetEnum.searchMessage:
                return (customBuilder?.searchMessage != null
                    ? customBuilder?.searchMessage!()
                    : Text(TIM_t("你必须自定义search bar，并处理点击跳转")))!;
              case GroupProfileWidgetEnum.operationDivider:
                return (customBuilder?.operationDivider != null
                    ? customBuilder?.operationDivider!()
                    : ImUikitGroupProfileWidget.operationDivider(theme))!;
              case GroupProfileWidgetEnum.groupTypeBar:
                return (customBuilder?.groupTypeBar != null
                    ? customBuilder?.groupTypeBar!(groupInfo.groupType)
                    : ImUikitGroupProfileWidget.groupType())!;
              case GroupProfileWidgetEnum.groupJoiningModeBar:
                final String groupType = groupInfo.groupType;
                if (!(isGroupOwner || isAdmin) ||
                    groupType == "Work" ||
                    groupType == "Meeting" ||
                    groupType == "AVChatRoom") {
                  return Container();
                }
                return (customBuilder?.groupJoiningModeBar != null
                    ? customBuilder?.groupJoiningModeBar!(
                        groupInfo.groupAddOpt ?? 1,
                        model.setGroupAddOpt,
                      )
                    : ImUikitGroupProfileWidget.groupAddOpt())!;
              case GroupProfileWidgetEnum.nameCardBar:
                return (customBuilder?.nameCardBar != null
                    ? customBuilder?.nameCardBar!(
                        model.getSelfNameCard(),
                        model.setNameCard,
                      )
                    : ImUikitGroupProfileWidget.nameCard())!;
              case GroupProfileWidgetEnum.muteGroupMessageBar:
                return (customBuilder?.muteGroupMessageBar != null
                    ? customBuilder?.muteGroupMessageBar!(
                        model.conversation?.recvOpt != 0,
                        model.setMessageDisturb,
                      )
                    : ImUikitGroupProfileWidget.messageDisturb())!;
              case GroupProfileWidgetEnum.pinedConversationBar:
                return (customBuilder?.pinedConversationBar != null
                    ? customBuilder?.pinedConversationBar!(
                        model.conversation?.isPinned ?? false,
                        model.pinedConversation,
                      )
                    : ImUikitGroupProfileWidget.pinedConversation())!;
              case GroupProfileWidgetEnum.buttonArea:
                return (customBuilder?.buttonArea != null
                    ? customBuilder?.buttonArea!(groupInfo, memberList)
                    : GroupProfileButtonArea(groupInfo.groupID, model))!;
              case GroupProfileWidgetEnum.customBuilderOne:
                return (customBuilder?.customBuilderOne != null
                    ? customBuilder?.customBuilderOne!(groupInfo, memberList)
                    // Please define the corresponding custom widget in `profileWidgetBuilder` before using it here.
                    : Text(TIM_t("如使用自定义区域，请在profileWidgetBuilder传入对应组件")))!;
              case GroupProfileWidgetEnum.customBuilderTwo:
                return (customBuilder?.customBuilderTwo != null
                    ? customBuilder?.customBuilderTwo!(groupInfo, memberList)
                    // Please define the corresponding custom widget in `profileWidgetBuilder` before using it here.
                    : Text(TIM_t("如使用自定义区域，请在profileWidgetBuilder传入对应组件")))!;
              case GroupProfileWidgetEnum.customBuilderThree:
                return (customBuilder?.customBuilderThree != null
                    ? customBuilder?.customBuilderThree!(groupInfo, memberList)
                    // Please define the corresponding custom widget in `profileWidgetBuilder` before using it here.
                    : Text(TIM_t("如使用自定义区域，请在profileWidgetBuilder传入对应组件")))!;
              case GroupProfileWidgetEnum.customBuilderFour:
                return (customBuilder?.customBuilderFour != null
                    ? customBuilder?.customBuilderFour!(groupInfo, memberList)
                    // Please define the corresponding custom widget in `profileWidgetBuilder` before using it here.
                    : Text(TIM_t("如使用自定义区域，请在profileWidgetBuilder传入对应组件")))!;
              case GroupProfileWidgetEnum.customBuilderFive:
                return (customBuilder?.customBuilderFive != null
                    ? customBuilder?.customBuilderFive!(groupInfo, memberList)
                    // Please define the corresponding custom widget in `profileWidgetBuilder` before using it here.
                    : Text(TIM_t("如使用自定义区域，请在profileWidgetBuilder传入对应组件")))!;
              default:
                return Container();
            }
          }).toList();
        }

        if (widget.builder != null) {
          return groupProfilePage(
            child: widget.builder!(context, groupInfo, memberList),
          );
        } else if (widget.profileWidgetsOrder != null) {
          return groupProfilePage(
            child: Column(
              children: [
                ..._renderWidgetsWithOrder(widget.profileWidgetsOrder!),
              ],
            ),
          );
        } else {
          return groupProfilePage(
            child: Column(
              children: [..._renderWidgetsWithOrder(_defaultWidgetOrder)],
            ),
          );
        }
      },
    );
  }
}
