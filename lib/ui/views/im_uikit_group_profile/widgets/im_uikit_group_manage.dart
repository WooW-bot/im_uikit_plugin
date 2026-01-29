import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable_plus_plus/flutter_slidable_plus_plus.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';
import 'package:im_uikit_plugin/data_services/core/im_uikit_wide_modal_operation_key.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/theme/ui_theme_view_model.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_profile/widget/im_uikit_operation_item.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';
import 'package:im_uikit_plugin/ui/widgets/column_menu.dart';
import 'package:im_uikit_plugin/ui/widgets/radio_button.dart';
import 'package:im_uikit_plugin/ui/widgets/wide_popup.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

GlobalKey<_GroupProfileAddAdminState> groupProfileAddAdminKey = GlobalKey();

class GroupProfileGroupManage extends StatefulWidget {
  const GroupProfileGroupManage({super.key});

  @override
  State<StatefulWidget> createState() => GroupProfileGroupManageState();
}

class GroupProfileGroupManageState
    extends ImUikitState<GroupProfileGroupManage> {
  bool isShowManageBox = false;

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    final model = Provider.of<UiGroupProfileModel>(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: isDesktopScreen
            ? null
            : Border(
                bottom: BorderSide(
                  color: theme.weakDividerColor ?? CommonColor.weakDividerColor,
                ),
              ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              final isDesktopScreen =
                  UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
              if (!isDesktopScreen) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        GroupProfileGroupManagePage(model: model),
                  ),
                );
              } else {
                setState(() {
                  isShowManageBox = !isShowManageBox;
                });
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  TIM_t("群管理"),
                  style: TextStyle(
                    fontSize: isDesktopScreen ? 14 : 16,
                    color: theme.darkTextColor,
                  ),
                ),
                AnimatedRotation(
                  turns: isShowManageBox ? 0.25 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_right,
                    color: theme.weakTextColor,
                  ),
                ),
              ],
            ),
          ),
          if (isShowManageBox) GroupProfileGroupManagePage(model: model),
        ],
      ),
    );
  }
}

/// 管理员设置页面
class GroupProfileGroupManagePage extends StatefulWidget {
  final UiGroupProfileModel model;

  const GroupProfileGroupManagePage({Key? key, required this.model})
    : super(key: key);

  @override
  State<StatefulWidget> createState() => _GroupProfileGroupManagePageState();
}

class _GroupProfileGroupManagePageState
    extends ImUikitState<GroupProfileGroupManagePage> {
  int? serverTime;

  @override
  void initState() {
    super.initState();
    getServerTime();
  }

  void getServerTime() async {
    final res = await ImSDKPlugin.imManager.getServerTime();
    setState(() {
      serverTime = res.data;
    });
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.model),
        ChangeNotifierProvider.value(value: serviceLocator<UiThemeViewModel>()),
      ],
      builder: (context, w) {
        final memberList = Provider.of<UiGroupProfileModel>(
          context,
        ).groupMemberList;
        final theme = Provider.of<UiThemeViewModel>(context).theme;
        final isAllMuted = widget.model.groupInfo?.isAllMuted ?? false;
        final bool isAllowMuteMember =
            (widget.model.groupInfo?.groupType ?? "") != GroupType.work.value;
        final isDesktopScreen =
            UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;

        Widget managePage() {
          return Column(
            children: [
              Container(
                padding: EdgeInsets.only(
                  top: 12,
                  left: isDesktopScreen ? 0 : 16,
                  bottom: isDesktopScreen ? 0 : 12,
                  right: isDesktopScreen ? 0 : 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: isDesktopScreen
                      ? null
                      : Border(
                          bottom: BorderSide(
                            color:
                                theme.weakDividerColor ??
                                CommonColor.weakDividerColor,
                          ),
                        ),
                ),
                child: InkWell(
                  onTap: isDesktopScreen
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GroupProfileSetManagerPage(
                                model: widget.model,
                              ),
                            ),
                          );
                        },
                  child: isDesktopScreen
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              TIM_t("群管理员"),
                              style: TextStyle(
                                fontSize: 14,
                                color: theme.darkTextColor,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              TIM_t("设置管理员"),
                              style: TextStyle(
                                fontSize: isDesktopScreen ? 14 : 16,
                                color: theme.darkTextColor,
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_right,
                              color: theme.weakTextColor,
                            ),
                          ],
                        ),
                ),
              ),
              if (isDesktopScreen)
                GroupProfileSetManagerPage(model: widget.model),
              if (!isDesktopScreen)
                Container(
                  padding: const EdgeInsets.only(
                    top: 12,
                    left: 16,
                    bottom: 12,
                    right: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(
                        color:
                            theme.weakDividerColor ??
                            CommonColor.weakDividerColor,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        TIM_t("全员禁言"),
                        style: TextStyle(
                          fontSize: 16,
                          color: theme.darkTextColor,
                        ),
                      ),
                      CupertinoSwitch(
                        value: isAllMuted,
                        onChanged: (value) async {
                          widget.model.setMuteAll(value);
                        },
                        activeColor: theme.primaryColor,
                      ),
                    ],
                  ),
                ),
              if (isDesktopScreen && isAllowMuteMember)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      TIM_t("禁言"),
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.darkTextColor,
                      ),
                    ),
                  ],
                ),
              if (isDesktopScreen)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: ImUikitOperationItem(
                    isEmpty: false,
                    operationName: TIM_t("全员禁言"),
                    type: "switch",
                    isUseCheckedBoxOnWide: true,
                    operationDescription: TIM_t("全员禁言开启后，只允许群主和管理员发言。"),
                    operationValue: isAllMuted,
                    onSwitchChange: (value) {
                      widget.model.setMuteAll(value);
                    },
                  ),
                ),
              if (!isDesktopScreen)
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 16,
                  ),
                  color: theme.weakBackgroundColor,
                  alignment: Alignment.topLeft,
                  child: Text(
                    TIM_t("全员禁言开启后，只允许群主和管理员发言。"),
                    style: TextStyle(fontSize: 12, color: theme.weakTextColor),
                  ),
                ),
              if (!isAllMuted && isAllowMuteMember)
                InkWell(
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.only(left: 16),
                    child: Container(
                      padding: !isDesktopScreen
                          ? const EdgeInsets.symmetric(vertical: 12)
                          : const EdgeInsets.only(bottom: 4),
                      decoration: isDesktopScreen
                          ? null
                          : BoxDecoration(
                              color: Colors.white,
                              border: Border(
                                bottom: BorderSide(
                                  color:
                                      theme.weakDividerColor ??
                                      CommonColor.weakDividerColor,
                                ),
                              ),
                            ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.add_circle_outline,
                            color: theme.primaryColor,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(TIM_t("添加需要禁言的群成员")),
                        ],
                      ),
                    ),
                  ),
                  onTap: () async {
                    Widget muteMember() {
                      return GroupProfileAddAdmin(
                        key: groupProfileAddAdminKey,
                        appbarTitle: TIM_t("设置禁言"),
                        memberList: memberList.where((element) {
                          final isMute = (serverTime != null
                              ? (element?.muteUntil ?? 0) > serverTime!
                              : false);
                          final isMember =
                              element!.role == GroupMemberRoleType.member.value;
                          return !isMute && isMember;
                        }).toList(),
                        selectCompletedHandler:
                            (context, selectedMember) async {
                              if (selectedMember.isNotEmpty) {
                                for (var member in selectedMember) {
                                  final userID = member!.userID;
                                  widget.model.muteGroupMember(
                                    userID,
                                    true,
                                    serverTime,
                                  );
                                }
                              }
                            },
                      );
                    }

                    if (isDesktopScreen) {
                      UikitWidePopup.showPopupWindow(
                        operationKey: UikitWideModalOperationKey.setMute,
                        context: context,
                        title: TIM_t("设置禁言"),
                        width: MediaQuery.of(context).size.width * 0.5,
                        height: MediaQuery.of(context).size.height * 0.8,
                        onSubmit: () {
                          groupProfileAddAdminKey.currentState?.onSubmit();
                        },
                        child: (onClose) => muteMember(),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => muteMember()),
                      );
                    }
                  },
                ),
              if (!isAllMuted && isAllowMuteMember)
                ...memberList
                    .where(
                      (element) => (serverTime != null
                          ? (element?.muteUntil ?? 0) > serverTime!
                          : false),
                    )
                    .map(
                      (e) => Container(
                        padding: isDesktopScreen
                            ? const EdgeInsets.only(left: 16)
                            : null,
                        child: GestureDetector(
                          onSecondaryTapDown: (details) {
                            UikitWidePopup.showPopupWindow(
                              operationKey:
                                  UikitWideModalOperationKey.setUnmute,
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
                                details.globalPosition.dy,
                              ),
                              child: (onClose) => UikitColumnMenu(
                                data: [
                                  ColumnMenuItem(
                                    label: TIM_t("删除"),
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      size: 16,
                                    ),
                                    onClick: () {
                                      widget.model.muteGroupMember(
                                        e.userID,
                                        false,
                                        serverTime,
                                      );
                                      onClose();
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                          child: _buildListItem(
                            context,
                            e!,
                            ActionPane(
                              motion: const DrawerMotion(),
                              children: [
                                SlidableAction(
                                  onPressed: (_) {
                                    widget.model.muteGroupMember(
                                      e.userID,
                                      false,
                                      serverTime,
                                    );
                                  },
                                  flex: 1,
                                  backgroundColor:
                                      theme.cautionColor ??
                                      CommonColor.cautionColor,
                                  autoClose: true,
                                  label: TIM_t("删除"),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
            ],
          );
        }

        return UikitScreenUtils.getDeviceWidget(
          context: context,
          desktopWidget: managePage(),
          defaultWidget: Scaffold(
            appBar: AppBar(
              title: Text(
                TIM_t("群管理"),
                style: TextStyle(color: theme.appbarTextColor, fontSize: 17),
              ),
              backgroundColor: theme.appbarBgColor ?? theme.primaryColor,
              shadowColor: theme.weakDividerColor,
              iconTheme: IconThemeData(color: theme.appbarTextColor),
              leading: IconButton(
                padding: const EdgeInsets.only(left: 16),
                constraints: const BoxConstraints(),
                icon: Image.asset(
                  'images/arrow_back.png',
                  package: 'tencent_cloud_chat_uikit',
                  height: 34,
                  width: 34,
                  color: theme.appbarTextColor,
                ),
                onPressed: () async {
                  if (isAllMuted != widget.model.groupInfo?.isAllMuted) {
                    widget.model.setMuteAll(isAllMuted);
                  }
                  Navigator.pop(context);
                },
              ),
            ),
            body: managePage(),
          ),
        );
      },
    );
  }
}

_getShowName(ImGroupMemberFullInfo? item) {
  final friendRemark = item?.friendRemark ?? "";
  final nameCard = item?.nameCard ?? "";
  final nickName = item?.nickName ?? "";
  final userID = item?.userID ?? "";
  return friendRemark.isNotEmpty
      ? friendRemark
      : nameCard.isNotEmpty
      ? nameCard
      : nickName.isNotEmpty
      ? nickName
      : userID;
}

Widget _buildListItem(
  BuildContext context,
  ImGroupMemberFullInfo memberInfo,
  ActionPane? endActionPane,
) {
  final theme = Provider.of<UiThemeViewModel>(context).theme;
  final isDesktopScreen =
      UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;

  Widget nameItem() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          ListTile(
            tileColor: Colors.black,
            leading: SizedBox(
              width: isDesktopScreen ? 30 : 36,
              height: isDesktopScreen ? 30 : 36,
              child: Avatar(
                faceUrl: memberInfo.faceUrl ?? "",
                showName: _getShowName(memberInfo),
                type: 2,
              ),
            ),
            title: Row(
              children: [
                Text(
                  _getShowName(memberInfo),
                  style: TextStyle(fontSize: isDesktopScreen ? 14 : 16),
                ),
              ],
            ),
            onTap: () {},
          ),
          if (!isDesktopScreen)
            Divider(
              thickness: 1,
              indent: 74,
              endIndent: 0,
              color: theme.weakDividerColor,
              height: 0,
            ),
        ],
      ),
    );
  }

  return UikitScreenUtils.getDeviceWidget(
    context: context,
    desktopWidget: nameItem(),
    defaultWidget: SingleChildScrollView(
      child: Slidable(endActionPane: endActionPane, child: nameItem()),
    ),
  );
}

/// 选择管理员
class GroupProfileSetManagerPage extends StatefulWidget {
  final UiGroupProfileModel model;

  const GroupProfileSetManagerPage({Key? key, required this.model})
    : super(key: key);

  @override
  State<StatefulWidget> createState() => _GroupProfileSetManagerPageState();
}

class _GroupProfileSetManagerPageState
    extends ImUikitState<GroupProfileSetManagerPage> {
  List<ImGroupMemberFullInfo?> _getAdminMemberList(
    List<ImGroupMemberFullInfo?> memberList,
  ) {
    return memberList
        .where((member) => member?.role == GroupMemberRoleType.admin.value)
        .toList();
  }

  List<ImGroupMemberFullInfo?> _getOwnerList(
    List<ImGroupMemberFullInfo?> memberList,
  ) {
    return memberList
        .where((member) => member?.role == GroupMemberRoleType.owner.value)
        .toList();
  }

  _removeAdmin(
    BuildContext context,
    ImGroupMemberFullInfo memberFullInfo,
  ) async {
    final res = await widget.model.setMemberToNormal(memberFullInfo.userID);
    if (res.code == 0) {
      onImCallback(
        ImUikitCallback(
          type: CallbackType.info,
          infoRecommendText: TIM_t("成功取消管理员身份"),
          infoCode: 6661003,
        ),
      );
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    return MultiProvider(
      providers: [ChangeNotifierProvider.value(value: widget.model)],
      builder: (context, w) {
        final model = Provider.of<UiGroupProfileModel>(context);
        final memberList = model.groupMemberList;
        final adminList = _getAdminMemberList(memberList);
        final ownerList = _getOwnerList(memberList);
        final String option2 = adminList.length.toString();
        final isDesktopScreen =
            UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;

        Widget adminPage() {
          return SingleChildScrollView(
            child: Column(
              children: [
                if (!isDesktopScreen)
                  Container(
                    alignment: Alignment.topLeft,
                    color: theme.weakDividerColor,
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 16,
                    ),
                    child: Text(
                      TIM_t("群主"),
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.weakTextColor,
                      ),
                    ),
                  ),
                if (isDesktopScreen)
                  Container(
                    alignment: Alignment.topLeft,
                    padding: const EdgeInsets.only(
                      top: 10,
                      bottom: 4,
                      left: 16,
                    ),
                    child: Text(
                      TIM_t("群主"),
                      style: TextStyle(fontSize: 14, color: theme.primaryColor),
                    ),
                  ),
                ...ownerList
                    .map(
                      (e) => Container(
                        padding: isDesktopScreen
                            ? const EdgeInsets.only(left: 16)
                            : null,
                        child: _buildListItem(context, e!, null),
                      ),
                    )
                    .toList(),
                if (!isDesktopScreen)
                  Container(
                    alignment: Alignment.topLeft,
                    color: theme.weakDividerColor,
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 16,
                    ),
                    child: Text(
                      TIM_t_para("管理员 ({{option2}}/10)", "管理员 ($option2/10)")(
                        option2: option2,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.weakTextColor,
                      ),
                    ),
                  ),
                if (isDesktopScreen)
                  Container(
                    alignment: Alignment.topLeft,
                    padding: const EdgeInsets.only(
                      top: 10,
                      bottom: 4,
                      left: 16,
                    ),
                    child: Text(
                      TIM_t_para("管理员 ({{option2}}/10)", "管理员 ($option2/10)")(
                        option2: option2,
                      ),
                      style: TextStyle(fontSize: 14, color: theme.primaryColor),
                    ),
                  ),
                InkWell(
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.only(left: 16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: isDesktopScreen
                          ? null
                          : BoxDecoration(
                              color: Colors.white,
                              border: Border(
                                bottom: BorderSide(
                                  color:
                                      theme.weakDividerColor ??
                                      CommonColor.weakDividerColor,
                                ),
                              ),
                            ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.add_circle_outline,
                            color: theme.primaryColor,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(TIM_t("添加管理员")),
                        ],
                      ),
                    ),
                  ),
                  onTap: () async {
                    if (isDesktopScreen) {
                      UikitWidePopup.showPopupWindow(
                        operationKey: UikitWideModalOperationKey.setAdmins,
                        context: context,
                        title: TIM_t("设置管理员"),
                        width: MediaQuery.of(context).size.width * 0.5,
                        height: MediaQuery.of(context).size.height * 0.8,
                        onSubmit: () {
                          groupProfileAddAdminKey.currentState?.onSubmit();
                        },
                        child: (onClose) => GroupProfileAddAdmin(
                          key: groupProfileAddAdminKey,
                          memberList: memberList
                              .where(
                                (element) =>
                                    element?.role ==
                                    GroupMemberRoleType.member.value,
                              )
                              .toList(),
                          appbarTitle: TIM_t("设置管理员"),
                          selectCompletedHandler:
                              (context, selectedMember) async {
                                if (selectedMember.isNotEmpty) {
                                  for (var member in selectedMember) {
                                    final userID = member!.userID;
                                    widget.model.setMemberToAdmin(userID);
                                  }
                                }
                              },
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GroupProfileAddAdmin(
                            key: groupProfileAddAdminKey,
                            memberList: memberList
                                .where(
                                  (element) =>
                                      element?.role ==
                                      GroupMemberRoleType.member.value,
                                )
                                .toList(),
                            appbarTitle: TIM_t("设置管理员"),
                            selectCompletedHandler:
                                (context, selectedMember) async {
                                  if (selectedMember.isNotEmpty) {
                                    for (var member in selectedMember) {
                                      final userID = member!.userID;
                                      widget.model.setMemberToAdmin(userID);
                                    }
                                  }
                                },
                          ),
                        ),
                      );
                    }
                  },
                ),
                ...adminList
                    .map(
                      (e) => GestureDetector(
                        onSecondaryTapDown: (details) {
                          UikitWidePopup.showPopupWindow(
                            operationKey:
                                UikitWideModalOperationKey.deleteAdmin,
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
                              details.globalPosition.dy,
                            ),
                            child: (onClose) => UikitColumnMenu(
                              data: [
                                ColumnMenuItem(
                                  label: TIM_t("删除"),
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    size: 16,
                                  ),
                                  onClick: () {
                                    _removeAdmin(context, e);
                                    onClose();
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                        child: Container(
                          padding: isDesktopScreen
                              ? const EdgeInsets.only(left: 16)
                              : null,
                          child: _buildListItem(
                            context,
                            e!,
                            ActionPane(
                              motion: const DrawerMotion(),
                              children: [
                                SlidableAction(
                                  onPressed: (_) {
                                    _removeAdmin(context, e);
                                  },
                                  flex: 1,
                                  backgroundColor:
                                      theme.cautionColor ??
                                      CommonColor.cautionColor,
                                  autoClose: true,
                                  label: TIM_t("删除"),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ],
            ),
          );
        }

        return UikitScreenUtils.getDeviceWidget(
          context: context,
          desktopWidget: adminPage(),
          defaultWidget: Scaffold(
            appBar: AppBar(
              title: Text(
                TIM_t("设置管理员"),
                style: TextStyle(color: theme.appbarTextColor, fontSize: 17),
              ),
              shadowColor: theme.weakDividerColor,
              backgroundColor: theme.appbarBgColor ?? theme.primaryColor,
              iconTheme: IconThemeData(color: theme.appbarTextColor),
            ),
            body: adminPage(),
          ),
        );
      },
    );
  }
}

/// 添加管理员
class GroupProfileAddAdmin extends StatefulWidget {
  final List<ImGroupMemberFullInfo?> memberList;
  final String appbarTitle;
  final void Function(
    BuildContext context,
    List<ImGroupMemberFullInfo?> selectedMemberList,
  )?
  selectCompletedHandler;

  const GroupProfileAddAdmin({
    Key? key,
    required this.memberList,
    this.selectCompletedHandler,
    required this.appbarTitle,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => _GroupProfileAddAdminState();
}

class _GroupProfileAddAdminState extends ImUikitState<GroupProfileAddAdmin> {
  List<ImGroupMemberFullInfo?> selectedMemberList = [];

  void onSubmit() {
    if (widget.selectCompletedHandler != null) {
      widget.selectCompletedHandler!(context, selectedMemberList);
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    Widget addAdminPage() {
      return SingleChildScrollView(
        child: Column(
          children: [
            Container(
              alignment: Alignment.topLeft,
              color: theme.weakDividerColor,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
              child: Text(
                TIM_t("群成员"),
                style: TextStyle(fontSize: 14, color: theme.weakTextColor),
              ),
            ),
            ...widget.memberList
                .map(
                  (e) => Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(
                          color:
                              theme.weakDividerColor ??
                              CommonColor.weakDividerColor,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 16,
                    ),
                    child: InkWell(
                      onTap: () {
                        final isChecked = selectedMemberList.contains(e);
                        if (isChecked) {
                          selectedMemberList.remove(e);
                        } else {
                          selectedMemberList.add(e);
                        }
                        setState(() {});
                      },
                      child: Row(
                        children: [
                          CheckBoxButton(
                            onlyShow: true,
                            isChecked: selectedMemberList.contains(e),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 36,
                            height: 36,
                            child: Avatar(
                              faceUrl: e?.faceUrl ?? "",
                              showName: _getShowName(e),
                              type: 2,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _getShowName(e),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ],
        ),
      );
    }

    return UikitScreenUtils.getDeviceWidget(
      context: context,
      desktopWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: addAdminPage(),
      ),
      defaultWidget: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.appbarTitle,
            style: TextStyle(color: theme.appbarTextColor, fontSize: 17),
          ),
          shadowColor: theme.weakDividerColor,
          backgroundColor: theme.appbarBgColor ?? theme.primaryColor,
          iconTheme: IconThemeData(color: theme.appbarTextColor),
          leadingWidth: 80,
          leading: TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(
              TIM_t("取消"),
              style: TextStyle(color: theme.appbarTextColor, fontSize: 14),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                onSubmit();
                Navigator.of(context).pop();
              },
              child: Text(
                TIM_t("完成"),
                style: TextStyle(color: theme.appbarTextColor, fontSize: 14),
              ),
            ),
          ],
        ),
        body: addAdminPage(),
      ),
    );
  }
}
