// ignore_for_file: camel_case_types

import 'package:flutter/cupertino.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_conversation_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/ui/widgets/unread_message.dart';
import 'package:provider/provider.dart';

typedef unreadCountBuilder = Widget Function(int unreadCount);

class ImUikitConversationTotalUnread extends ImUikitStatelessWidget {
  final UiConversationViewModel model =
      serviceLocator<UiConversationViewModel>();
  final int? unreadCount;
  final unreadCountBuilder? builder;
  final double? width;
  final double? height;

  ImUikitConversationTotalUnread({
    this.width = 22.0,
    this.height = 22.0,
    this.unreadCount,
    this.builder,
    super.key,
  });

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return MultiProvider(
      providers: [ChangeNotifierProvider.value(value: model)],
      child: Consumer<UiConversationViewModel>(
        builder: (context, value, child) {
          if (value.totalUnReadCount == 0) {
            return Container();
          }

          if (builder != null) {
            return builder!(value.totalUnReadCount);
          }
          return UnreadMessage(
            unreadCount: unreadCount ?? value.totalUnReadCount,
            width: width,
            height: height,
          );
        },
      ),
    );
  }
}
