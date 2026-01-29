import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/add_friend_life_cycle.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_self_info_view_model.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/core/im_uikit_wide_modal_operation_key.dart';
import 'package:im_uikit_plugin/data_services/friendship/friendship_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_add_friend/im_uikit_send_application.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';
import 'package:im_uikit_plugin/ui/widgets/wide_popup.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

import '../../../theme/ui_theme.dart';

class ImUikitAddFriend extends StatefulWidget {
  final bool? isShowDefaultGroup;

  /// You may navigate to user profile page, if friendship relationship exists.
  final Function(String userID) onTapAlreadyFriendsItem;

  /// The life cycle hooks for adding friends and contact business logic
  final AddFriendLifeCycle? lifeCycle;

  /// The callback function to close the widget upon completion by the parent component.
  final VoidCallback? closeFunc;

  const ImUikitAddFriend({
    super.key,
    this.isShowDefaultGroup = false,
    this.lifeCycle,
    required this.onTapAlreadyFriendsItem,
    this.closeFunc,
  });

  @override
  State<StatefulWidget> createState() => _ImUikitAddFriendState();
}

class _ImUikitAddFriendState extends ImUikitState<ImUikitAddFriend> {
  final TextEditingController _controller = TextEditingController();
  final CoreServicesImpl _coreServicesImpl = serviceLocator<CoreServicesImpl>();
  final FriendshipServices _friendshipServices =
      serviceLocator<FriendshipServices>();
  final UiSelfInfoViewModel _selfInfoViewModel =
      serviceLocator<UiSelfInfoViewModel>();
  final FocusNode _focusNode = FocusNode();
  bool isFocused = false;
  bool showResult = false;
  List<ImUserFullInfo>? searchResult;

  Widget _searchResultItemBuilder(ImUserFullInfo friendInfo, UiTheme theme) {
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;

    final faceUrl = friendInfo.faceUrl ?? "";
    final userID = friendInfo.userId ?? "";
    final String showName =
        ((friendInfo.nickName != null && friendInfo.nickName!.isNotEmpty)
            ? friendInfo.nickName
            : userID) ??
        "";
    return InkWell(
      onTap: () async {
        final checkFriend = await _friendshipServices.checkFriend(
          userIDList: [userID],
          checkType: FriendTypeEnum.IM_FRIEND_TYPE_SINGLE,
        );
        if (checkFriend != null) {
          final res = checkFriend.first;
          if (res.resultCode == 0 && res.resultType != 0) {
            widget.onTapAlreadyFriendsItem(userID);
            return;
          }
        }

        if (userID == _selfInfoViewModel.loginInfo?.userId) {
          widget.onTapAlreadyFriendsItem(userID);
          return;
        }

        if (isDesktopScreen) {
          if (widget.closeFunc != null) {
            widget.closeFunc!();
          }
          UikitWidePopup.showPopupWindow(
            operationKey: UikitWideModalOperationKey.addFriend,
            context: context,
            width: MediaQuery.of(context).size.width * 0.3,
            height: MediaQuery.of(context).size.width * 0.4,
            title: TIM_t("添加好友"),
            child: (closeFuncSendApplication) => SendApplication(
              lifeCycle: widget.lifeCycle,
              isShowDefaultGroup: widget.isShowDefaultGroup ?? false,
              friendInfo: friendInfo,
              model: _selfInfoViewModel,
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => SendApplication(
                lifeCycle: widget.lifeCycle,
                isShowDefaultGroup: widget.isShowDefaultGroup ?? false,
                friendInfo: friendInfo,
                model: _selfInfoViewModel,
              ),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          // crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: isDesktopScreen ? 38 : 48,
              height: isDesktopScreen ? 38 : 48,
              margin: const EdgeInsets.only(right: 16),
              child: Avatar(faceUrl: faceUrl, showName: showName),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showName,
                  style: TextStyle(
                    color: theme.darkTextColor,
                    fontSize: isDesktopScreen ? 16 : 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "ID: $userID",
                  style: TextStyle(fontSize: 12, color: theme.weakTextColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _searchResultBuilder(
    List<ImUserFullInfo>? searchResult,
    UiTheme theme,
  ) {
    final noResult = searchResult == null || searchResult.isEmpty;
    if (noResult) {
      return [
        Container(
          margin: const EdgeInsets.only(top: 20),
          child: Center(
            child: Text(
              TIM_t("该用户不存在"),
              style: TextStyle(color: theme.weakTextColor, fontSize: 14),
            ),
          ),
        ),
      ];
    }
    return searchResult.map((e) => _searchResultItemBuilder(e, theme)).toList();
  }

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      final _isFocused = _focusNode.hasFocus;
      isFocused = _isFocused;
      setState(() {});
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  searchFriend(String params) async {
    final response = await _coreServicesImpl.getUsersInfo(userIDList: [params]);
    if (response.code == 0) {
      setState(() {
        searchResult = response.data;
      });
    } else {
      setState(() {
        searchResult = null;
      });
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;
    return MultiProvider(
      providers: [ChangeNotifierProvider.value(value: _selfInfoViewModel)],
      builder: (BuildContext context, Widget? w) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      autofocus: true,
                      focusNode: _focusNode,
                      controller: _controller,
                      onChanged: (value) {
                        if (value.trim().isEmpty) {
                          setState(() {
                            showResult = false;
                          });
                        }
                      },
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) {
                        final searchParams = _controller.text;
                        if (searchParams.trim().isNotEmpty) {
                          searchFriend(searchParams);
                          showResult = true;
                          _focusNode.requestFocus();
                          setState(() {});
                        }
                      },
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.search_outlined,
                          color: theme.weakTextColor,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            width: 0,
                            style: BorderStyle.none,
                          ),
                        ),
                        contentPadding: EdgeInsets.zero,
                        hintStyle: TextStyle(color: theme.weakTextColor),
                        fillColor: theme.inputFillColor,
                        filled: true,
                        hintText: TIM_t("搜索用户 ID"),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (showResult)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SingleChildScrollView(
                    child: Column(
                      children: _searchResultBuilder(searchResult, theme),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
