// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/im_uikit_plugin.dart';

class ImUikitGroupProfileExample extends StatelessWidget {
  final String? groupID;

  const ImUikitGroupProfileExample({super.key, this.groupID});

  @override
  Widget build(BuildContext context) {
    return ImUikitGroupProfile(
      groupID: groupID ??
          '@TGS#1X2AML5H6', // Please fill in here according to the actual cleaning
    );
  }
}
