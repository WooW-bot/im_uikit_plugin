// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/im_uikit_plugin.dart';

class ImUikitAddGroupExample extends StatelessWidget {
  const ImUikitAddGroupExample({super.key});

  @override
  Widget build(BuildContext context) {
    return ImUikitAddGroup(
      onTapExistGroup: (groupID, conversation) {
      },
    );
  }
}
