import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';
import 'package:im_uikit_plugin/theme/color.dart';
import 'package:im_uikit_plugin/ui/utils/platform.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class EmojiPanel extends ImUikitStatelessWidget {
  final void Function(int unicode) onTapEmoji;
  final void Function() onSubmitted;
  final void Function() delete;
  final bool showBottomContainer;

  EmojiPanel({
    super.key,
    required this.onTapEmoji,
    required this.onSubmitted,
    required this.delete,
    this.showBottomContainer = true, // 可选参数，是否展示下方的底部导航栏
  });

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    // ignore: avoid_print
    Logger.info(
      TIM_t(
        "暂未安装表情包插件，如需使用表情相关功能，请根据本文档安装：https://cloud.tencent.com/document/product/269/70746",
      ),
    );
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            height: showBottomContainer ? 190 : 248,
            // color: theme.weakBackgroundColor,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Text(TIM_t("暂无表情包"))],
            ),
          ),
          showBottomContainer
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SingleChildScrollView(
                      child: Container(
                        // color: Colors.white,
                        margin: const EdgeInsets.only(right: 25),
                        // height: MediaQuery.of(context).padding.bottom,
                        child: ElevatedButton(
                          child: Text(TIM_t("发送")),
                          style: ElevatedButton.styleFrom(),
                          onPressed: () {
                            onSubmitted();
                          },
                        ),
                      ),
                    ),
                  ],
                )
              : Container(),
        ],
      ),
    );
  }
}

class EmojiItem extends ImUikitStatelessWidget {
  EmojiItem({super.key, required this.name, required this.unicode});

  final String name;
  final int unicode;

  // final String toUser;
  // final int type;
  // final Function close;
  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return DefaultTextStyle(
      style: TextStyle(
        fontSize: (PlatformUtils().isAndroid) ? 20 : 26,
        color: hexToColor("f9453d"),
      ),
      child: Text(String.fromCharCode(unicode)),
    );
  }
}
