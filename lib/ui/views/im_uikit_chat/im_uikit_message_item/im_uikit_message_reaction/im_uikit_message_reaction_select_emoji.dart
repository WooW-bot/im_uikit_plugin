import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_text_field/im_uikit_emoji_panel.dart'
    as emoji;
import 'package:im_uikit_plugin/ui/widgets/emoji.dart';
import 'package:im_uikit_plugin/ui/widgets/extended_wrap/extended_wrap.dart';

import 'message_reaction_emoji.dart';

enum SelectEmojiPanelPosition { up, down }

class ImUikitMessageReactionEmojiSelectPanel extends StatefulWidget {
  final ValueChanged<int> onSelect;
  final bool isShowMoreSticker;
  final ValueChanged<bool> onClickShowMore;

  const ImUikitMessageReactionEmojiSelectPanel({
    super.key,
    required this.onSelect,
    required this.isShowMoreSticker,
    required this.onClickShowMore,
  });

  @override
  State<StatefulWidget> createState() =>
      ImUikitMessageReactionEmojiSelectPanelState();
}

class ImUikitMessageReactionEmojiSelectPanelState
    extends ImUikitState<ImUikitMessageReactionEmojiSelectPanel> {
  bool isShowMore = false;

  _buildSimplePanel(UiTheme theme) {
    final List<Map<String, Object>> emojiData = messageReactionEmojiData;
    final isDesktopScreen =
        UikitScreenUtils.getFormFactor() == DeviceType.Desktop;
    return Material(
      color: Colors.white,
      child: ExtendedWrap(
        maxLines: widget.isShowMoreSticker ? 5 : 1,
        spacing: 18,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 24,
        children: [
          if (!isDesktopScreen)
            GestureDetector(
              onTap: () {
                widget.onClickShowMore(!widget.isShowMoreSticker);
              },
              child: SizedBox(
                height: 34,
                child: Icon(
                  widget.isShowMoreSticker
                      ? Icons.cancel_outlined
                      : Icons.add_circle_outline_outlined,
                  color: hexToColor("444444"),
                  size: 26,
                ),
              ),
            ),
          ...emojiData.map((e) {
            var item = Emoji.fromJson(e);
            return SizedBox(
              // width: 50,
              child: InkWell(
                splashColor: Colors.white,
                onTap: () {
                  widget.onSelect(item.unicode);
                },
                child: emoji.EmojiItem(name: item.name, unicode: item.unicode),
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    return Container(child: _buildSimplePanel(theme));
  }
}
