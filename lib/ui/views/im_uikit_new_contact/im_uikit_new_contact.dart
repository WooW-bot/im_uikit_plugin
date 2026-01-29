import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/new_contact_life_cycle.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_friendship_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme_view_model.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';
import 'package:provider/provider.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

typedef NewContactItemBuilder =
    Widget Function(BuildContext context, ImFriendApplication applicationInfo);

class ImUikitNewContact extends StatefulWidget {
  /// the callback when accept friend request
  final void Function(ImFriendApplication applicationInfo)? onAccept;

  /// the callback when reject friend request
  final void Function(ImFriendApplication applicationInfo)? onRefuse;

  /// the widget builder when no friend request exists
  final Widget Function(BuildContext context)? emptyBuilder;

  /// the builder for the request item
  final NewContactItemBuilder? itemBuilder;

  /// the life cycle hooks for new contact business logic
  final NewContactLifeCycle? lifeCycle;

  const ImUikitNewContact({
    super.key,
    this.lifeCycle,
    this.onAccept,
    this.onRefuse,
    this.emptyBuilder,
    this.itemBuilder,
  });

  @override
  State<StatefulWidget> createState() => _ImUikitNewContactState();
}

class _ImUikitNewContactState extends ImUikitState<ImUikitNewContact> {
  late UiFriendshipViewModel model = serviceLocator<UiFriendshipViewModel>();

  _getShowName(ImFriendApplication item) {
    return CommonUtils.checkString(item.nickname) ??
        CommonUtils.checkString(item.userID);
  }

  Widget _itemBuilder(
    BuildContext context,
    ImFriendApplication applicationInfo,
  ) {
    final theme = Provider.of<UiThemeViewModel>(context).theme;
    final showName = _getShowName(applicationInfo);
    final faceUrl = applicationInfo.faceUrl ?? "";
    final applicationText = applicationInfo.addWording ?? "";
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;

    return Material(
      color: theme.wideBackgroundColor,
      child: InkWell(
        onTap: () {},
        child: Container(
          padding: EdgeInsets.only(
            top: isDesktopScreen ? 6 : 10,
            left: 16,
            right: isDesktopScreen ? 16 : 0,
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.only(bottom: isDesktopScreen ? 10 : 12),
                margin: const EdgeInsets.only(right: 12),
                child: SizedBox(
                  height: isDesktopScreen ? 30 : 40,
                  width: isDesktopScreen ? 30 : 40,
                  child: Avatar(faceUrl: faceUrl, showName: showName),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(top: 10, bottom: 20),
                  decoration: BoxDecoration(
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
                      Padding(
                        padding: EdgeInsets.only(
                          top: (applicationText.isNotEmpty && isDesktopScreen)
                              ? 10
                              : 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              showName,
                              style: TextStyle(
                                color: theme.darkTextColor,
                                fontSize: isDesktopScreen ? 14 : 18,
                              ),
                            ),
                            if (applicationText.isNotEmpty && isDesktopScreen)
                              const SizedBox(height: 4),
                            if (applicationText.isNotEmpty && isDesktopScreen)
                              Text(
                                applicationText,
                                style: TextStyle(
                                  color: theme.weakTextColor,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(child: Container()),
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: theme.primaryColor,
                              border: Border.all(
                                width: 1,
                                color:
                                    theme.weakTextColor ??
                                    CommonColor.weakTextColor,
                              ),
                            ),
                            child: Text(
                              TIM_t("同意"),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isDesktopScreen ? 12 : null,
                              ),
                            ),
                          ),
                          onTap: () async {
                            await model.acceptFriendApplication(
                              applicationInfo.userID,
                              applicationInfo.type,
                            );
                            model.loadData();
                            if (widget.onAccept != null) {
                              widget.onAccept!(applicationInfo);
                            }
                            // widget?.onAccept();
                          },
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.white,
                              border: Border.all(
                                width: 1,
                                color:
                                    theme.weakTextColor ??
                                    CommonColor.weakTextColor,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            child: Text(
                              TIM_t("拒绝"),
                              style: TextStyle(
                                color: theme.primaryColor,
                                fontSize: isDesktopScreen ? 12 : null,
                              ),
                            ),
                          ),
                          onTap: () async {
                            await model.refuseFriendApplication(
                              applicationInfo.userID,
                              applicationInfo.type,
                            );
                            model.loadData();
                            if (widget.onRefuse != null) {
                              widget.onRefuse!(applicationInfo);
                            }
                            // refuse(context);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  NewContactItemBuilder _getItemBuilder() {
    return widget.itemBuilder ?? _itemBuilder;
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return MultiProvider(
      providers: [ChangeNotifierProvider.value(value: model)],
      builder: (BuildContext context, Widget? w) {
        final model = Provider.of<UiFriendshipViewModel>(context);
        model.newContactLifeCycle = widget.lifeCycle;
        final newContactList = model.friendApplicationList;
        if (newContactList != null && newContactList.isNotEmpty) {
          return ListView.builder(
            shrinkWrap: true,
            itemCount: newContactList.length,
            itemBuilder: (context, index) {
              final friendInfo = newContactList[index]!;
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
