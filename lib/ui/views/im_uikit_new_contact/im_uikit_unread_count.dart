import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_friendship_view_model.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/ui/widgets/unread_message.dart';
import 'package:provider/provider.dart';

class ImUikitUnreadCount extends StatefulWidget {
  final double width;
  final double height;

  const ImUikitUnreadCount({super.key, this.width = 22.0, this.height = 22.0});

  @override
  State<StatefulWidget> createState() => _ImUikitUnreadCountState();
}

class _ImUikitUnreadCountState extends ImUikitState<ImUikitUnreadCount> {
  final UiFriendshipViewModel model = serviceLocator<UiFriendshipViewModel>();

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return ChangeNotifierProvider.value(
      value: model,
      child: Consumer<UiFriendshipViewModel>(
        builder: (context, value, child) {
          final friendApplicationAmount = value.friendApplicationAmount;
          if (friendApplicationAmount > 0) {
            return UnreadMessage(
              width: widget.width,
              height: widget.height,
              unreadCount: friendApplicationAmount,
            );
          }
          return Container();
        },
      ),
    );
  }
}
