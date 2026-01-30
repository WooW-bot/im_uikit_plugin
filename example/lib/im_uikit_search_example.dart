// ignore_for_file: avoid_print, file_names, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/im_uikit_plugin.dart';

class ImUikitSearchExample extends StatelessWidget {
  const ImUikitSearchExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ImUikitSearch(
      onTapConversation: (conv, message) {},
      onEnterConversation: (ImConversation conversation, String keyword) {},
    );
  }
}
