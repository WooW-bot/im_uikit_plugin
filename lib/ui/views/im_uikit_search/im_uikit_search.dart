import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_search_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/im_uikit_search_friend.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/im_uikit_search_group.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/im_uikit_search_msg.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/im_uikit_search_not_support.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_indicator.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_search/pureUI/im_uikit_search_input.dart';
import 'package:provider/provider.dart';

class ImUikitSearch extends StatefulWidget {
  /// the callback after clicking the conversation item
  final Function(ImConversation, ImMessage?) onTapConversation;

  /// [Deprecated] : You are supposed to use [ImUikitSearchMsgDetail],
  /// if you tend to search inside a specific conversation, includes c2c and group.
  final ImConversation? conversation;

  /// [Deprecated] : You are supposed to use [onEnterSearchInConversation],
  /// though the effects are the same.
  final Function(ImConversation conversation, String initKeyword)?
  onEnterConversation;

  /// On click each conversation from 'Chat history' and searching for historical message in it.
  final Function(ImConversation conversation, String initKeyword)?
  onEnterSearchInConversation;

  final VoidCallback? onBack;

  final bool? isAutoFocus;

  const ImUikitSearch({
    required this.onTapConversation,
    super.key,
    @Deprecated(
      "You are supposed to use [ImUikitSearchMsgDetail], if you tend to search inside a specific conversation, includes c2c and group",
    )
    this.conversation,
    @Deprecated(
      "You are supposed to use [onEnterSearchInConversation], though the effects are the same.",
    )
    this.onEnterConversation,
    this.isAutoFocus = true,
    this.onEnterSearchInConversation,
    this.onBack,
  });

  @override
  State<StatefulWidget> createState() => ImUikitSearchState();
}

class ImUikitSearchState extends ImUikitState<ImUikitSearch> {
  late TextEditingController textEditingController = TextEditingController();
  final model = serviceLocator<UiSearchViewModel>();
  final FocusNode focusNode = FocusNode();
  GlobalKey<dynamic> inputTextField = GlobalKey();
  List<SearchType> searchTypes = [
    SearchType.group,
    SearchType.contact,
    SearchType.history,
  ];

  @override
  void initState() {
    super.initState();
    model.initSearch();
    model.initConversationMsg();
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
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
        List<ImFriendInfoResult> friendResultList =
            Provider.of<UiSearchViewModel>(context).friendList ?? [];
        List<ImMessageSearchResultItem> msgList =
            Provider.of<UiSearchViewModel>(context).msgList ?? [];
        List<ImGroupInfo> groupList =
            Provider.of<UiSearchViewModel>(context).groupList ?? [];
        int totalMsgCount = Provider.of<UiSearchViewModel>(
          context,
        ).totalMsgCount;
        return GestureDetector(
          onTap: () {
            FocusScopeNode currentFocus = FocusScope.of(context);
            if (!currentFocus.hasPrimaryFocus) {
              currentFocus.unfocus();
            }
          },
          child: Scaffold(
            body: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                ImUikitSearchInput(
                  focusNode: focusNode,
                  key: inputTextField,
                  isAutoFocus: widget.isAutoFocus,
                  onChange: (String value) {
                    model.searchByKey(value);
                  },
                  controller: textEditingController,
                  prefixIcon: Icon(
                    Icons.search,
                    size: 16,
                    color: hexToColor("979797"),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          if ((friendResultList.isEmpty ||
                                  !(searchTypes.contains(
                                    SearchType.contact,
                                  ))) &&
                              (groupList.isEmpty ||
                                  !(searchTypes.contains(SearchType.group))) &&
                              (totalMsgCount == 0 ||
                                  !(searchTypes.contains(SearchType.history))))
                            ImUikitSearchIndicator(
                              typeList: searchTypes,
                              onChange: (list) {
                                setState(() {
                                  searchTypes = list;
                                });
                              },
                            ),
                          if (searchTypes.contains(SearchType.contact))
                            ImUikitSearchFriend(
                              onTapConversation: (conversation, message) {
                                focusNode.unfocus();
                                Future.delayed(
                                  const Duration(milliseconds: 100),
                                  () {
                                    widget.onTapConversation(
                                      conversation,
                                      message,
                                    );
                                  },
                                );
                              },
                              friendResultList: friendResultList,
                            ),
                          if (searchTypes.contains(SearchType.group))
                            ImUikitSearchGroup(
                              groupList: groupList,
                              onTapConversation: (conversation, message) {
                                focusNode.unfocus();
                                Future.delayed(
                                  const Duration(milliseconds: 100),
                                  () {
                                    widget.onTapConversation(
                                      conversation,
                                      message,
                                    );
                                  },
                                );
                              },
                            ),
                          if (searchTypes.contains(SearchType.history))
                            ImUikitSearchMsg(
                              onTapConversation: widget.onTapConversation,
                              keyword: textEditingController.text,
                              totalMsgCount: totalMsgCount,
                              msgList: msgList,
                              onEnterConversation:
                                  (
                                    ImConversation conversation,
                                    String keyword,
                                  ) {
                                    if (widget.onEnterSearchInConversation !=
                                        null) {
                                      widget.onEnterSearchInConversation!(
                                        conversation,
                                        keyword,
                                      );
                                    } else if (widget.onEnterConversation !=
                                        null) {
                                      widget.onEnterConversation!(
                                        conversation,
                                        keyword,
                                      );
                                    }
                                  },
                            ),
                        ],
                      ),
                    ),
                    onTap: () {
                      if (widget.onBack != null) {
                        widget.onBack!();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
