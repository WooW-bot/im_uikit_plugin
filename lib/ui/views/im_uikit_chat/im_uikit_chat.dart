// ignore_for_file: must_be_immutable, avoid_print

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/listener/im_group_listener.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/chat_life_cycle.dart';
import 'package:im_uikit_plugin/business_logic/listener_model/ui_group_listener_model.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_conversation_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_self_info_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/theme/ui_theme_view_model.dart';
import 'package:im_uikit_plugin/ui/constants/history_message_constant.dart';
import 'package:im_uikit_plugin/ui/controller/im_uikit_chat_controller.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/frame.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_app_bar/im_uikit_appbar.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_chat_config.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_list/im_uikit_chat_history_message_list_config.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_list/im_uikit_chat_history_message_list_item.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_list/im_uikit_history_message_list_container.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_list/im_uikit_tongue/im_uikit_chat_history_message_list_tongue.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_multi_select_panel.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_send_file.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_text_field/at_member_panel.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_text_field/im_uikit_more_panel.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_text_field/im_uikit_text_field.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_text_field/im_uikit_text_field_controller.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scroll_to_index/scroll_to_index.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';
import 'package:tencent_cloud_uikit_core/tencent_cloud_uikit_core.dart';
import 'package:tim_ui_kit_sticker_plugin/tim_ui_kit_sticker_plugin.dart';

class ImUikitChat extends StatefulWidget {
  int startTime = 0;
  int endTime = 0;

  /// The chat controller you tend to used.
  /// You have to provide this before using it since tencent_cloud_chat_uikit 0.1.4.
  final ImUikitChatController? controller;

  /// [Update] It is suggested to provide the `ImConversation` once directly, since tencent_cloud_chat_uikit 1.5.0.
  /// `conversationID` / `conversationType` / `groupAtInfoList` / `conversationShowName` are not necessary to be provided, unless you want to cover these fields manually.
  final ImConversation conversation;

  /// The ID of the Group that the topic belongs to, only need for topic.
  final String? groupID;

  /// Conversation id, use for load history message list.
  /// This field is not necessary to be provided, when `conversation` is provided, unless you want to cover this field manually.
  final String? conversationID;

  /// Conversation type.
  /// This field is not necessary to be provided, when `conversation` is provided, unless you want to cover this field manually.
  final ConvType? conversationType;

  /// use for customize avatar
  final Widget Function(BuildContext context, ImMessage message)?
  userAvatarBuilder;

  /// Use for show conversation name.
  /// This field is not necessary to be provided, when `conversation` is provided, unless you want to cover this field manually.
  final String? conversationShowName;

  /// Avatar and name in message reaction tap callback.
  final void Function(String userID, TapDownDetails tapDetails)? onTapAvatar;

  /// Avatar and name in message reaction secondary tap callback.
  final void Function(String userID, TapDownDetails tapDetails)?
  onSecondaryTapAvatar;

  @Deprecated(
    "Nickname will not shows in one-to-one chat, if you tend to control it in group chat, please use `isShowSelfNameInGroup` and `isShowOthersNameInGroup` from `config: ImUikitChatConfig` instead",
  )
  /// Should show the nick name.
  final bool showNickName;

  /// Message item builder, can customize partial message item for different types or the layout for the whole line.
  final MessageItemBuilder? messageItemBuilder;

  /// Is show unread message count, default value is false
  final bool showTotalUnReadCount;

  /// Deprecated("Please use [extraTipsActionItemBuilder] instead")
  final Widget? Function(
    ImMessage message,
    Function() closeTooltip, [
    Key? key,
    BuildContext? context,
  ])?
  exteraTipsActionItemBuilder;

  /// The builder for extra tips action.
  final Widget? Function(
    ImMessage message,
    Function() closeTooltip, [
    Key? key,
    BuildContext? context,
  ])?
  extraTipsActionItemBuilder;

  /// The text of draft shows in TextField.
  /// [Recommend]: You can specify this field with the draftText from ImConversation.
  final String? draftText;

  /// The target message been jumped just after entering the chat page.
  final ImMessage? initFindingMsg;

  /// The hint text shows at input field.
  final String? textFieldHintText;

  /// The configuration for appbar.
  final AppBar? appBarConfig;

  /// The configuration for historical message list.
  final ImUikitHistoryMessageListConfig? mainHistoryListConfig;

  /// The configuration for more panel, can customize actions.
  final MorePanelConfig? morePanelConfig;

  /// The builder for the tongue on the right bottom.
  /// Used for back to bottom, shows the count of unread new messages,
  /// and prompts the messages that @ user.
  final TongueItemBuilder? tongueItemBuilder;

  /// The `groupAtInfoList` from `ImConversation`.
  /// This field is not necessary to be provided, when `conversation` is provided,
  /// unless you want to cover this field manually.
  final List<ImGroupAtInfo?>? groupAtInfoList;

  /// The configuration for the whole `ImUikitChat` widget.
  final ImUikitChatConfig? config;

  /// The callback for jumping to the page for `TIMUIKitGroupApplicationList`
  /// or other pages to deal with enter group application for group administrator manually,
  /// in the case of [public group].
  /// The parameter here is `String groupID`
  final ValueChanged<String>? onDealWithGroupApplication;

  /// The generator for the abstract summary preview of a message,
  /// typically used in replied and forwarded messages.
  /// Returns `null` to use the default message summary.
  final String? Function(ImMessage message)? abstractMessageBuilder;

  /// The configuration for tool tips panel, long press messages will show this panel.
  final ToolTipsConfig? toolTipsConfig;

  /// The life cycle for chat business logic.
  final ChatLifeCycle? lifeCycle;

  /// The top fixed widget.
  final Widget? topFixWidget;

  /// Specify the custom small png emoji packages.
  final List<CustomEmojiFaceData> customEmojiStickerList;

  final Widget? customAppBar;

  final Widget? inputTopBuilder;

  /// Custom emoji panel.
  final CustomStickerPanel? customStickerPanel;

  /// This parameter accepts a custom widget to be displayed when the mouse hovers over a message,
  /// replacing the default message hover action bar.
  /// Applicable only on desktop platforms.
  /// If provided, the default message action functionality will appear in the right-click context menu instead.
  /// Returns `null` to use default hover bar.
  final Widget? Function(ImMessage message)? customMessageHoverBarOnDesktop;

  /// Custom text field
  final Widget Function(BuildContext context)? textFieldBuilder;

  /// An optional parameter `groupMemberList` can be provided.
  /// `groupMemberList` accepts a list of nullable `ImGroupMemberFullInfo` objects.
  /// The purpose of this parameter is to allow the client to supply a pre-fetched list
  /// of group member information. If this list is provided, it will not make
  /// additional network requests to fetch the group member information internally.
  List<ImGroupMemberFullInfo?>? groupMemberList;

  ImUikitChat({
    super.key,
    this.groupID,
    required this.conversation,
    this.conversationID,
    this.conversationType,
    this.groupMemberList,
    this.conversationShowName,
    this.abstractMessageBuilder,
    this.onTapAvatar,
    @Deprecated(
      "Nickname will not show in one-to-one chat, if you tend to control it in group chat, please use `isShowSelfNameInGroup` and `isShowOthersNameInGroup` from `config: ImUikitChatConfig` instead",
    )
    this.showNickName = false,
    this.showTotalUnReadCount = false,
    this.messageItemBuilder,
    @Deprecated("Please use [extraTipsActionItemBuilder] instead")
    this.exteraTipsActionItemBuilder,
    this.extraTipsActionItemBuilder,
    this.draftText,
    this.textFieldHintText,
    this.initFindingMsg,
    this.userAvatarBuilder,
    this.appBarConfig,
    this.controller,
    this.morePanelConfig,
    this.customStickerPanel,
    this.config = const ImUikitChatConfig(),
    this.tongueItemBuilder,
    this.groupAtInfoList,
    this.mainHistoryListConfig,
    this.onDealWithGroupApplication,
    this.toolTipsConfig,
    this.lifeCycle,
    this.topFixWidget = const SizedBox(),
    this.textFieldBuilder,
    this.customEmojiStickerList = const [],
    this.customAppBar,
    this.inputTopBuilder,
    this.onSecondaryTapAvatar,
    this.customMessageHoverBarOnDesktop,
  }) {
    startTime = DateTime.now().millisecondsSinceEpoch;
  }

  @override
  State<StatefulWidget> createState() => _TUIChatState();
}

class _TUIChatState extends ImUikitState<ImUikitChat> {
  UiChatSeparateViewModel model = UiChatSeparateViewModel();
  final UiSelfInfoViewModel selfInfoViewModel =
      serviceLocator<UiSelfInfoViewModel>();
  final UiThemeViewModel themeViewModel = serviceLocator<UiThemeViewModel>();
  final UiConversationViewModel conversationViewModel =
      serviceLocator<UiConversationViewModel>();
  ImUikitInputTextFieldController textFieldController =
      ImUikitInputTextFieldController();
  bool isInit = false;
  final UiChatGlobalModel chatGlobalModel = serviceLocator<UiChatGlobalModel>();
  bool _dragging = false;
  ImGroupListener? _groupListener;

  final GlobalKey alignKey = GlobalKey();
  final GlobalKey listContainerKey = GlobalKey();

  late AutoScrollController autoController = AutoScrollController(
    viewportBoundaryGetter: () =>
        Rect.fromLTRB(0, 0, 0, MediaQuery.of(context).padding.bottom),
    axis: Axis.vertical,
  );

  late AutoScrollController atMemberPanelScroll = AutoScrollController(
    viewportBoundaryGetter: () =>
        Rect.fromLTRB(0, 0, 0, MediaQuery.of(context).padding.bottom),
    axis: Axis.vertical,
  );

  Widget? _joinInGroupCallWidget;

  @override
  void initState() {
    super.initState();
    if (kProfileMode) {
      Frame.init();
    }
    _addGroupListener();
    model.abstractMessageBuilder = widget.abstractMessageBuilder;
    model.onTapAvatar = widget.onTapAvatar;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      widget.endTime = DateTime.now().millisecondsSinceEpoch;
      int timeSpend = widget.endTime - widget.startTime;
      Logger.info("Page render time:$timeSpend ms");
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      updateDraft();
    });
  }

  @override
  void dispose() {
    super.dispose();
    if (kProfileMode) {
      Frame.destroy();
    }
    _removeGroupListener();
    model.dispose();
  }

  @override
  void didUpdateWidget(ImUikitChat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.conversationID != oldWidget.conversationID) {
      isInit = false;
      chatGlobalModel.clearCurrentConversation();
      model = UiChatSeparateViewModel();
      model.abstractMessageBuilder = widget.abstractMessageBuilder;
      model.onTapAvatar = widget.onTapAvatar;
      Future.delayed(const Duration(milliseconds: 50), () {
        updateDraft();
        textFieldController.requestFocus();
        try {
          autoController.jumpTo(autoController.position.minScrollExtent);
          autoController.jumpTo(autoController.position.minScrollExtent);
          // ignore: empty_catches
        } catch (e) {}
      });
    }
    if (oldWidget.textFieldBuilder != null && widget.textFieldBuilder == null) {
      textFieldController = ImUikitInputTextFieldController();
    }
    if (oldWidget.groupMemberList != widget.groupMemberList) {
      model.groupMemberList = widget.groupMemberList;
    }
  }

  void _addGroupListener() {
    _groupListener = ImGroupListener(
      onGroupAttributeChanged:
          (String groupID, Map<String, String> groupAttributeMap) {
            if (groupID == widget.conversationID) {
              _updateJoinInGroupCallWidget();
            }
          },
    );
    ImSDKPlugin.imManager.getGroupManager().setGroupListener(_groupListener!);
  }

  void _removeGroupListener() {
    if (_groupListener != null) {
      ImSDKPlugin.imManager.getGroupManager().setGroupListener(null);
      _groupListener = null;
    }
  }

  updateDraft() async {
    final isTopic = widget.conversation.conversationID.contains("@TOPIC#");
    if (isTopic) {
      final topicInfoList = await ImSDKPlugin.imManager
          .getGroupManager()
          .getTopicInfoList(
            groupID: widget.groupID!,
            topicIDList: [widget.conversation.conversationID],
          );
      final topicInfo = topicInfoList.data?.first.topicInfo;
      final draftText = topicInfo?.draftText;
      if (CommonUtils.checkString(draftText) != null) {
        textFieldController.setTextField(draftText!);
      }
    }
  }

  Widget _renderJoinGroupApplication(int amount, UiTheme theme) {
    String option1 = amount.toString();
    return Container(
      height: 36,
      decoration: BoxDecoration(color: hexToColor("f6eabc")),
      child: GestureDetector(
        onTap: () {
          if (widget.onDealWithGroupApplication != null) {
            widget.onDealWithGroupApplication!(_getConvID());
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              TIM_t_para("{{option1}} 条入群请求", "$option1 条入群请求")(
                option1: option1,
              ),
              style: const TextStyle(fontSize: 12),
            ),
            Container(
              margin: const EdgeInsets.only(left: 12),
              child: Text(
                TIM_t("去处理"),
                style: TextStyle(fontSize: 12, color: theme.primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTitle() {
    return CommonUtils.checkString(widget.conversationShowName) ??
        widget.conversation.showName ??
        "Chat";
  }

  String _getConvID() {
    return CommonUtils.checkString(widget.conversationID) ??
        (widget.conversation.type == 1
            ? widget.conversation.userID
            : widget.conversation.groupID) ??
        "";
  }

  ConvType _getConvType() {
    return widget.conversation.type == 1 ? ConvType.c2c : ConvType.group;
  }

  _updateJoinInGroupCallWidget() async {
    if (_getConvType() != ConvType.group) {
      return;
    }
    final w = await TUICore.instance.raiseExtension(
      TUIExtensionID.joinInGroup,
      {GROUP_ID: widget.conversationID!},
    );
    if (w != _joinInGroupCallWidget) {
      setState(() {
        _joinInGroupCallWidget = w;
      });
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    final isBuild = isInit;
    isInit = true;
    _updateJoinInGroupCallWidget();

    return ImUikitChatProviderScope(
      model: model,
      groupID: widget.groupID,
      scrollController: autoController,
      textFieldController: textFieldController,
      conversationID: _getConvID(),
      groupMemberList: widget.groupMemberList,
      conversationType: _getConvType(),
      lifeCycle: widget.lifeCycle,
      config: widget.config,
      isBuild: isBuild,
      providers: [Provider(create: (_) => widget.config)],
      builder: (context, model, w) {
        final UiChatGlobalModel chatGlobalModel =
            Provider.of<UiChatGlobalModel>(context, listen: true);

        widget.controller?.model = model;
        widget.controller?.textFieldController = textFieldController;
        widget.controller?.scrollController = autoController;
        List<ImGroupApplication> filteredApplicationList = [];
        if (widget.conversationType == ConvType.group &&
            widget.onDealWithGroupApplication != null) {
          filteredApplicationList = chatGlobalModel.groupApplicationList.where((
            item,
          ) {
            return (item.groupID == widget.conversationID) &&
                item.handleStatus == 0;
          }).toList();
        }

        final selfUserID = selfInfoViewModel.loginInfo?.userId;
        final UiGroupListenerModel groupListenerModel =
            Provider.of<UiGroupListenerModel>(context, listen: true);
        final NeedUpdate? needUpdate = groupListenerModel.needUpdate;
        if (needUpdate != null && needUpdate.groupID == widget.conversationID) {
          groupListenerModel.needUpdate = null;
          switch (needUpdate.updateType) {
            case UpdateType.groupInfo:
              model.loadGroupInfo(_getConvID());
              break;
            case UpdateType.memberEnter:
              model.processGroupMemberListEnter(
                groupID: _getConvID(),
                memberList: needUpdate.extraData,
              );
              break;
            case UpdateType.memberLeave:
              model.processGroupMemberListLeave(
                groupID: _getConvID(),
                memberList: needUpdate.extraData,
              );
              break;
            default:
              break;
          }
        }

        List<CustomEmojiFaceData> customImageSmallPngEmojiPackages = [];
        if (widget.config?.stickerPanelConfig?.customStickerPackages != null &&
            widget
                .config!
                .stickerPanelConfig!
                .customStickerPackages
                .isNotEmpty) {
          customImageSmallPngEmojiPackages = widget
              .config!
              .stickerPanelConfig!
              .customStickerPackages
              .where((element) => element.isEmoji == true)
              .map((e) {
                return CustomEmojiFaceData(
                  name: e.name,
                  isEmoji: true,
                  icon: e.menuItem.url ?? "",
                  list: e.stickerList.map((e) => e.url ?? "").toList(),
                );
              })
              .toList();
        }
        if (customImageSmallPngEmojiPackages.isEmpty) {
          customImageSmallPngEmojiPackages.addAll(
            widget.customEmojiStickerList,
          );
        }

        return GestureDetector(
          onTap: () {
            textFieldController.hideAllPanel();
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            appBar: (widget.customAppBar == null)
                ? ImUikitAppBar(
                    showTotalUnReadCount: widget.showTotalUnReadCount,
                    config: widget.appBarConfig,
                    conversationShowName: _getTitle(),
                    conversationID: _getConvID(),
                    showC2cMessageEditStatus:
                        widget.config?.showC2cMessageEditStatus ?? true,
                  )
                : null,
            body: DropTarget(
              onDragDone: (detail) {
                setState(() {
                  _dragging = false;
                  sendFileWithConfirmation(
                    files: detail.files,
                    conversation: widget.conversation,
                    conversationType: _getConvType(),
                    model: model,
                    theme: theme,
                    context: context,
                  );
                });
              },
              onDragEntered: (detail) {
                setState(() {
                  _dragging = true;
                });
              },
              onDragExited: (detail) {
                setState(() {
                  _dragging = false;
                });
              },
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.customAppBar != null) widget.customAppBar!,
                      if (filteredApplicationList.isNotEmpty)
                        _renderJoinGroupApplication(
                          filteredApplicationList.length,
                          theme,
                        ),
                      if (widget.topFixWidget != null) widget.topFixWidget!,
                      if (_joinInGroupCallWidget != null)
                        Center(child: _joinInGroupCallWidget!),
                      Expanded(
                        child: Container(
                          color: theme.chatBgColor,
                          child: Align(
                            key: alignKey,
                            alignment: Alignment.topCenter,
                            child: Listener(
                              child: ImUikitHistoryMessageListContainer(
                                customMessageHoverBarOnDesktop:
                                    widget.customMessageHoverBarOnDesktop,
                                conversation: widget.conversation,
                                groupMemberInfo: model.groupMemberList
                                    ?.firstWhere(
                                      (element) =>
                                          element?.userID == selfUserID,
                                      orElse: () => null,
                                    ),
                                textFieldController: textFieldController,
                                customEmojiStickerList:
                                    widget.customEmojiStickerList,
                                key: listContainerKey,
                                isAllowScroll: true,
                                userAvatarBuilder: widget.userAvatarBuilder,
                                toolTipsConfig: widget.toolTipsConfig,
                                groupAtInfoList: widget.groupAtInfoList,
                                tongueItemBuilder: widget.tongueItemBuilder,
                                onLongPressForOthersHeadPortrait:
                                    (String? userId, String? nickName) {
                                      textFieldController.longPressToAt(
                                        nickName,
                                        userId,
                                      );
                                    },
                                mainHistoryListConfig:
                                    widget.mainHistoryListConfig,
                                initFindingMsg: widget.initFindingMsg,
                                extraTipsActionItemBuilder:
                                    widget.extraTipsActionItemBuilder ??
                                    widget.exteraTipsActionItemBuilder,
                                conversationType: _getConvType(),
                                scrollController: autoController,
                                onSecondaryTapAvatar:
                                    widget.onSecondaryTapAvatar,
                                onTapAvatar: widget.onTapAvatar,
                                // ignore: deprecated_member_use_from_same_package
                                showNickName: widget.showNickName,
                                messageItemBuilder: widget.messageItemBuilder,
                                conversationID: _getConvID(),
                              ),
                            ),
                          ),
                        ),
                      ),
                      widget.inputTopBuilder ?? Container(),
                      Selector<UiChatSeparateViewModel, bool>(
                        builder: (context, value, child) {
                          return value
                              ? MultiSelectPanel(
                                  conversationType: _getConvType(),
                                )
                              : (widget.textFieldBuilder != null
                                    ? widget.textFieldBuilder!(context)
                                    : ImUikitInputTextField(
                                        chatConfig: widget.config,
                                        groupID: widget.groupID,
                                        atMemberPanelScroll:
                                            atMemberPanelScroll,
                                        groupType:
                                            widget.conversation.groupType,
                                        currentConversation:
                                            widget.conversation,
                                        model: model,
                                        controller: textFieldController,
                                        customEmojiStickerList:
                                            customImageSmallPngEmojiPackages,
                                        customStickerPanel:
                                            widget.customStickerPanel,
                                        morePanelConfig: widget.morePanelConfig,
                                        scrollController: autoController,
                                        conversationID: _getConvID(),
                                        conversationType: _getConvType(),
                                        initText:
                                            CommonUtils.checkString(
                                              widget.draftText,
                                            ) ??
                                            (PlatformUtils().isWeb
                                                ? CommonUtils.checkString(
                                                    conversationViewModel
                                                        .getWebDraft(
                                                          conversationID: widget
                                                              .conversation
                                                              .conversationID,
                                                        ),
                                                  )
                                                : CommonUtils.checkString(
                                                    widget
                                                        .conversation
                                                        .draftText,
                                                  )),
                                        hintText: widget.textFieldHintText,
                                        showMorePanel:
                                            widget
                                                .config
                                                ?.isAllowShowMorePanel ??
                                            true,
                                        showSendAudio:
                                            widget
                                                .config
                                                ?.isAllowSoundMessage ??
                                            true,
                                        showSendEmoji:
                                            widget.config?.isAllowEmojiPanel ??
                                            true,
                                      ));
                        },
                        selector: (c, model) {
                          return model.isMultiSelect;
                        },
                      ),
                    ],
                  ),
                  if (_dragging)
                    ImUikitSendFile(conversation: widget.conversation),
                  AtMemberPanel(
                    atMemberPanelScroll: atMemberPanelScroll,
                    onSelectMember: (member) =>
                        textFieldController.handleAtMember(member),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class ImUikitChatProviderScope extends StatelessWidget {
  final UiChatGlobalModel globalModel = serviceLocator<UiChatGlobalModel>();
  UiChatSeparateViewModel? model;
  final UiGroupListenerModel groupListenerModel =
      serviceLocator<UiGroupListenerModel>();
  final UiThemeViewModel themeViewModel = serviceLocator<UiThemeViewModel>();
  final Widget? child;

  /// You could get the model from here, and transfer it to other widget from TUIKit.
  final Widget Function(BuildContext, UiChatSeparateViewModel, Widget?) builder;
  final List<SingleChildWidget>? providers;

  /// `ImUikitChatController` needs to be provided if you use it outside.
  final ImUikitChatController? controller;

  /// The global config for ImUikitChat.
  final ImUikitChatConfig? config;

  /// Conversation id, use for get history message list.
  final String conversationID;

  final String? groupID;

  /// Conversation type
  final ConvType conversationType;

  /// The life cycle for chat business logic.
  final ChatLifeCycle? lifeCycle;

  /// The controller for text field.
  final ImUikitInputTextFieldController? textFieldController;

  final bool? isBuild;

  final AutoScrollController? scrollController;

  /// An optional parameter `groupMemberList` can be provided.
  /// `groupMemberList` accepts a list of nullable `ImGroupMemberFullInfo` objects.
  /// The purpose of this parameter is to allow the client to supply a pre-fetched list
  /// of group member information. If this list is provided, it will not make
  /// additional network requests to fetch the group member information internally.
  List<ImGroupMemberFullInfo?>? groupMemberList;

  ImUikitChatProviderScope({
    super.key,
    this.child,
    this.providers,
    this.groupMemberList,
    this.textFieldController,
    required this.builder,
    this.model,
    this.groupID,
    this.isBuild,
    required this.conversationID,
    required this.conversationType,
    this.controller,
    this.config,
    this.lifeCycle,
    this.scrollController,
  }) {
    if (isBuild ?? false) {
      return;
    }
    model ??= UiChatSeparateViewModel();
    controller?.model = model;
    controller?.textFieldController = textFieldController;
    controller?.scrollController = scrollController;
    if (config != null) {
      model?.chatConfig = config!;
    }
    model?.lifeCycle = lifeCycle;
    model?.initForEachConversation(
      conversationType,
      conversationID,
      (String value) {
        textFieldController?.textEditingController?.text = value;
      },
      preGroupMemberList: groupMemberList,
      groupID: groupID,
    );
    model?.showC2cMessageEditStatus = (conversationType == ConvType.c2c
        ? config?.showC2cMessageEditStatus ?? true
        : false);
    loadData();
  }

  loadData() {
    // if (model!.haveMoreData) {
    model!.loadChatRecord(
      count: kIsWeb ? 15 : HistoryMessageDartConstant.getCount,
    );
    // }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: model),
        ChangeNotifierProvider.value(value: globalModel),
        ChangeNotifierProvider.value(value: themeViewModel),
        ChangeNotifierProvider.value(value: groupListenerModel),
        Provider(create: (_) => const ImUikitChatConfig()),
        ...?providers,
      ],
      child: child,
      builder: (context, w) => builder(context, model!, w),
    );
  }
}
