import 'package:flutter/material.dart';
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/im_uikit_plugin.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IM UIKit',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(title: 'IM Chat UIKit'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  final String title;

  const MyHomePage({super.key, required this.title});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  CoreServicesImpl imCoreInstance = IMUIKitCore.getInstance();

  int getAppId() {
    return const int.fromEnvironment('APPID', defaultValue: 10001);
  }

  String getUserID() {
    return const String.fromEnvironment('LOGINUSERID', defaultValue: "10001");
  }

  String getSecret() {
    return const String.fromEnvironment(
      'SECRET',
      defaultValue:
          "461a9d131dc59d1843a72b99e3d7a05d875950917d9758718693a15822abab38",
    );
  }

  String getUsersig() {
    return const String.fromEnvironment('USERSIG', defaultValue: "");
  }

  @override
  void initState() {
    super.initState();
    initImUikit();
  }

  initImUikit() async {
    int appID = getAppId();
    String userid = getUserID();
    String secret = getSecret();
    String usersig = getUsersig();

    if (appID == 0 || userid == '' || secret == '' || usersig == '') {
      Logger.info("The running parameters are abnormal, please check");
      return;
    }

    await imCoreInstance.init(
      appID: appID,
      logLevel: LogLevel.IM_LOG_DEBUG,
      listener: ImSDKListener(
        onConnectFailed: (code, error) {},
        onConnectSuccess: () {},
        onConnecting: () {},
        onKickedOffline: () {},
        onSelfInfoUpdated: (ImUserFullInfo info) {},
        onUserSigExpired: () {},
      ),
    );
    ImCallback res = await imCoreInstance.login(
      userID: userid,
      userSig: usersig,
    );
    Logger.info(
      "Log in to Tencent Cloud Instant Messaging IM Return：${res.toJson()}",
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
