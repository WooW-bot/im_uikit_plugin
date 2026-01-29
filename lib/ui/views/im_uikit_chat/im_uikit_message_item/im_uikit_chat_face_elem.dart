import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_separate_view_model.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_item/im_uikit_message_reaction/im_uikit_message_reaction_wrapper.dart';

class ImUikitFaceElem extends StatefulWidget {
  final String path;
  final bool isShowJump;
  final VoidCallback? clearJump;
  final ImMessage message;
  final bool? isShowMessageReaction;
  final UiChatSeparateViewModel model;

  const ImUikitFaceElem({
    super.key,
    required this.path,
    required this.isShowJump,
    this.clearJump,
    required this.message,
    this.isShowMessageReaction,
    required this.model,
  });

  @override
  State<StatefulWidget> createState() => _TIMUIKitTextElemState();
}

class _TIMUIKitTextElemState extends ImUikitState<ImUikitFaceElem> {
  bool isFromNetwork() {
    return widget.path.startsWith('http');
  }

  createPathFromNative(String path) {
    String prefix = "";
    String suffix = "";
    if (widget.model.chatConfig.faceURIPrefix != null) {
      prefix = widget.model.chatConfig.faceURIPrefix!(path);
    }
    if (widget.model.chatConfig.faceURISuffix != null) {
      suffix = widget.model.chatConfig.faceURISuffix!(path);
    }
    return "$prefix$path$suffix";
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor(context) == DeviceType.Desktop;
    return ImUikitMessageReactionWrapper(
      chatModel: widget.model,
      isShowJump: widget.isShowJump,
      isFromSelf: widget.message.isSelf ?? true,
      clearJump: widget.clearJump,
      message: widget.message,
      isShowMessageReaction: widget.isShowMessageReaction ?? true,
      child: Container(
        padding: const EdgeInsets.all(10),
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.of(context).size.width * (isDesktopScreen ? 0.1 : 0.3),
        ),
        child: isFromNetwork()
            ? Image.network(widget.path)
            : Image.asset(createPathFromNative(widget.path)),
      ),
    );
  }
}
