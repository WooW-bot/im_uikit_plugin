// ignore_for_file: file_names, avoid_print
import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/ui/views/im_uikit_conversation/im_uikit_conversation.dart';
import 'package:im_uikit_plugin_example/im_uikit_chat_example.dart';

class ImUikitConversationExample extends StatelessWidget {
  const ImUikitConversationExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ImUikitConversation(
      onTapItem: (value) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ImUikitChatExample(selectedConversation: value),
          ),
        );
      },
    );
  }
}
