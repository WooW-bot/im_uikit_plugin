import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';

abstract class ImStatelessWidget extends StatelessWidget {
  const ImStatelessWidget({super.key});

  // override这个函数来承接处理onImCallback回调。
  // 目前base层，会自动触发`CallbackType.flutterError`类型Flutter Framework异常。
  // 其他类型callback请自行处理。
  void onImCallback(ImUikitCallback callbackValue) {
    // TODO: 这里后续看看要不要默认加上报逻辑。
  }

  bool isAndroidDevice() {
    return !kIsWeb && Platform.isAndroid;
  }

  bool isIosDevice() {
    return !kIsWeb && Platform.isIOS;
  }

  bool isWebDevice() {
    return kIsWeb;
  }

  @override
  Widget build(BuildContext context) {
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      onImCallback(
        ImUikitCallback(
          type: CallbackType.flutterError,
          stackTrace: details.stack,
          errorMsg: "Error from Flutter",
        ),
      );
    };
    return imBuild(context);
  }

  // 请override这个方法来render界面
  Widget imBuild(BuildContext context);
}
