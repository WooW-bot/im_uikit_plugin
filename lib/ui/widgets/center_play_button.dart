import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_stateless_widget.dart';

class CenterPlayButton extends ImUikitStatelessWidget {
  CenterPlayButton({
    super.key,
    required this.show,
    required this.isPlaying,
    this.onPressed,
  });

  final bool show;
  final bool isPlaying;
  final VoidCallback? onPressed;

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return Material(
      color: Colors.transparent,
      child: Container(
        color: Colors.transparent,
        child: Center(
          child: AnimatedOpacity(
            opacity: show ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: GestureDetector(
              child: IconButton(
                iconSize: 86,
                icon: Image.asset(
                  'images/play.png',
                  package: 'tencent_cloud_chat_uikit',
                ),
                onPressed: onPressed,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
