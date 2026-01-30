// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/im_uikit_plugin.dart';

class ImUikitProfileExample extends StatelessWidget {
  final String? userID;
  const ImUikitProfileExample({super.key, this.userID});

  @override
  Widget build(BuildContext context) {
    return ImUikitProfile(
      userID: userID ?? "10040818", // Please fill in here according to the actual cleaning
    );
  }
}
