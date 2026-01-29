import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_search_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/im_uikit_search_not_support.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_input.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_item.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_show_all.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

import '../../utils/platform.dart';
import '../../utils/time_ago.dart';

class ImUikitSearchMsgDetail extends StatefulWidget {
  /// Conversation need search
  final ImConversation currentConversation;

  /// initial keyword
  final String keyword;

  final List<ImMessage>? initMessageList;

  /// the callback after clicking each conversation message item
  final Function(ImConversation, ImMessage?) onTapConversation;

  final bool? isAutoFocus;

  const ImUikitSearchMsgDetail({
    super.key,
    this.isAutoFocus = true,
    required this.currentConversation,
    required this.keyword,
    required this.onTapConversation,
    this.initMessageList,
  });

  @override
  State<StatefulWidget> createState() => ImUikitSearchMsgDetailState();
}

class ImUikitSearchMsgDetailState extends ImUikitState<ImUikitSearchMsgDetail> {
  final model = serviceLocator<UiSearchViewModel>();
  String keywordState = "";
  int currentPage = 0;
  final FocusNode focusNode = FocusNode();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    keywordState = widget.keyword;
    updateMsgResult(widget.keyword, true);
  }

  (bool isRevoke, bool isRevokeByAdmin) isRevokeMessage(ImMessage? message) {
    if (message == null) {
      return (false, false);
    }
    if (message.status == 6) {
      return (true, false);
    } else {
      try {
        final customData = jsonDecode(message.cloudCustomData ?? "{}");
        final isRevoke = customData["isRevoke"] ?? false;
        final revokeByAdmin = customData["revokeByAdmin"] ?? false;
        return (isRevoke, revokeByAdmin);
      } catch (e) {
        return (false, false);
      }
    }
  }

  String _getMsgElem(ImMessage message) {
    final msgType = MessageElemType.fromValue(message.elemType);
    final revokeStatus = isRevokeMessage(message);
    final isRevokedMessage = revokeStatus.$1;
    final isAdminRevoke = revokeStatus.$2;
    if (isRevokedMessage) {
      final isSelf = message.isSelf ?? true;
      final option2 = isAdminRevoke
          ? TIM_t("管理员")
          : (isSelf ? TIM_t("您") : message.nickName ?? message.sender);
      return TIM_t_para("{{option2}}撤回了一条消息", "$option2撤回了一条消息")(
        option2: option2,
      );
    }
    switch (msgType) {
      case MessageElemType.custom:
        return TIM_t("[自定义]");
      case MessageElemType.sound:
        return TIM_t("[语音]");
      case MessageElemType.text:
        return message.textElem!.text as String;
      case MessageElemType.face:
        return TIM_t("[表情]");
      case MessageElemType.file:
        final option1 = message.fileElem!.fileName;
        return TIM_t_para("[文件] {{option1}}", "[文件] $option1")(
          option1: option1,
        );
      case MessageElemType.image:
        return TIM_t("[图片]");
      case MessageElemType.video:
        return TIM_t("[视频]");
      case MessageElemType.location:
        return TIM_t("[位置]");
      case MessageElemType.merger:
        return TIM_t("[聊天记录]");
      default:
        return TIM_t("未知消息");
    }
  }

  List<Widget> _renderListMessage(
    List<ImMessage> msgList,
    BuildContext context,
    bool isDesktopScreen,
  ) {
    List<Widget> listWidget = [];

    listWidget = msgList.map((message) {
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: ImUikitSearchItem(
          faceUrl: message.faceUrl ?? "",
          showName:
              CommonUtils.checkString(message.nickName) ??
              CommonUtils.checkString(message.userID) ??
              message.sender ??
              "",
          lineOne:
              CommonUtils.checkString(message.nickName) ??
              CommonUtils.checkString(message.userID) ??
              message.sender ??
              "",
          lineOneRight: (isDesktopScreen && message.timestamp != null)
              ? TimeAgo().getTimeForMessage(message.timestamp!)
              : null,
          lineTwo: _getMsgElem(message),
          onClick: () {
            focusNode.unfocus();
            widget.onTapConversation(widget.currentConversation, message);
          },
        ),
      );
    }).toList();
    return listWidget;
  }

  updateMsgResult(String? keyword, bool isNewSearch) {
    if (isNewSearch) {
      setState(() {
        currentPage = 0;
        keywordState = keyword!;
      });
    }
    model.getMsgForConversation(
      keyword ?? keywordState,
      widget.currentConversation.conversationID,
      currentPage,
    );
    setState(() {
      currentPage = currentPage + 1;
    });
  }

  Widget _renderShowALl(bool isShowMore) {
    return (isShowMore == true)
        ? Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            decoration: const BoxDecoration(color: Colors.white),
            child: ImUikitSearchShowAll(
              textShow: TIM_t("更多聊天记录"),
              onClick: () => {updateMsgResult(null, false)},
            ),
          )
        : Container();
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final theme = value.theme;
    if (PlatformUtils().isWeb) {
      return ImUikitSearchNotSupport();
    }
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(
          value: serviceLocator<UiSearchViewModel>(),
        ),
      ],
      builder: (context, w) {
        final isDesktopScreen =
            UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;

        List<ImMessage> currentMsgListForConversation =
            Provider.of<UiSearchViewModel>(
              context,
            ).currentMsgListForConversation;
        final currentText = _controller.text;
        if (currentMsgListForConversation.isEmpty &&
            widget.initMessageList != null &&
            widget.initMessageList!.isNotEmpty &&
            currentText.isEmpty) {
          currentMsgListForConversation = widget.initMessageList!;
        }

        final int totalMsgInConversationCount = Provider.of<UiSearchViewModel>(
          context,
        ).totalMsgInConversationCount;
        return GestureDetector(
          onTap: () {
            FocusScopeNode currentFocus = FocusScope.of(context);
            if (!currentFocus.hasPrimaryFocus) {
              currentFocus.unfocus();
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isDesktopScreen)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 30,
                        height: 30,
                        child: Avatar(
                          faceUrl: widget.currentConversation.faceUrl ?? "",
                          showName: "",
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        widget.currentConversation.showName ??
                            widget.currentConversation.userID ??
                            "",
                        style: TextStyle(
                          fontSize: 16,
                          color: theme.darkTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ImUikitSearchInput(
                focusNode: focusNode,
                controller: _controller,
                isAutoFocus: widget.isAutoFocus,
                onChange: (String value) {
                  updateMsgResult(value, true);
                },
                initValue: widget.keyword,
                prefixIcon: Icon(
                  Icons.search,
                  size: 16,
                  color: hexToColor("979797"),
                ),
              ),
              Expanded(
                child: Scrollbar(
                  controller: _scrollController,
                  child: ListView(
                    controller: _scrollController,
                    children: [
                      ..._renderListMessage(
                        currentMsgListForConversation,
                        context,
                        isDesktopScreen,
                      ),
                      _renderShowALl(
                        keywordState.isNotEmpty &&
                            totalMsgInConversationCount >
                                currentMsgListForConversation.length,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
