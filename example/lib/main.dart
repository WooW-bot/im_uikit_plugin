// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/im_uikit_plugin.dart';

import 'im_uikit_add_friend_example.dart';
import 'im_uikit_add_group_example.dart';
import 'im_uikit_black_list_example.dart';
import 'im_uikit_chat_example.dart';
import 'im_uikit_contact_example.dart';
import 'im_uikit_conversation_example.dart';
import 'im_uikit_group_example.dart';
import 'im_uikit_group_profile_example.dart';
import 'im_uikit_new_contact_example.dart';
import 'im_uikit_profile_example.dart';
import 'im_uikit_search_example.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tencent IM UIKit',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // Try running your application with "flutter run". You'll see the
        // application has a blue toolbar. Then, without quitting the app, try
        // changing the primarySwatch below to Colors.green and then invoke
        // "hot reload" (press "r" in the console where you ran "flutter run",
        // or simply save your changes to "hot reload" in a Flutter IDE).
        // Notice that the counter didn't reset back to zero; the application
        // is not restarted.
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(title: 'Tencent Cloud Chat UIKit'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key, required this.title}) : super(key: key);

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  void initState() {
    super.initState();
    initTIMUIKIT();
  }

  CoreServicesImpl timCoreInstance = IMUIKitCore.getInstance();

  int getSDKAPPID() {
    return const int.fromEnvironment('SDK_APPID', defaultValue: 1600115754);
  }

  String getUserID() {
    return const String.fromEnvironment('LOGINUSERID', defaultValue: "parker");
  }

  String getSecret() {
    return const String.fromEnvironment(
      'SECRET',
      defaultValue:
          "82b3523e8ea984c1cc54337566891a823554a55221ddfe8f843e25491e25c412",
    );
  }

  String getUsersig() {
    return const String.fromEnvironment(
      'USERSIG',
      defaultValue:
          "eJwtjF0LgjAYRv-Lbg17J841oRuhmwr6DopurC19GRtriijRf8*0u*c5B86bHNeHsFGepCQKgUyGj1LZGp84YJd73Y-RVFLnzqEkKU0AKGWcxaNRrUOves4YiwBgpDWaH*OJYFwIOvtXsOjDe6iM0LvzIliaqGwf1vKg7S4y09v76xRvfNZVorzepqummJPPF7AWMsU_",
    );
  }

  initTIMUIKIT() async {
    int sdkappid = getSDKAPPID();
    String userid = getUserID();
    String secret = getSecret();
    String usersig = getUsersig();
    if (sdkappid == 0 || userid == '' || secret == '' || usersig == '') {
      print("The running parameters are abnormal, please check");
      return;
    }
    await timCoreInstance.init(
      appID: sdkappid,
      logLevel: LogLevel.debug,
      listener: ImSDKListener(
        onConnectFailed: (code, error) {},
        onConnectSuccess: () {},
        onConnecting: () {},
        onKickedOffline: () {},
        onSelfInfoUpdated: (ImUserFullInfo info) {},
        onUserSigExpired: () {},
      ),
    );
    ImCallback res = await timCoreInstance.login(
      userID: userid,
      userSig: usersig,
    );
    print(
      "Log in to Tencent Cloud Instant Messaging IM Return：${res.toJson()}",
    );
  }

  getAPIWidget(String apiName) {
    switch (apiName) {
      case 'ImUikitConversation':
        return const ImUikitConversationExample();
      case 'ImUikitChat':
        return const ImUikitChatExample();
      case 'ImUikitProfile':
        return const ImUikitProfileExample();
      case 'TIMUIKitAddFriend':
        return const ImUikitAddFriendExample();
      case 'ImUikitAddGroup':
        return const ImUikitAddGroupExample();
      case 'ImUikitBlackList':
        return const ImUikitBlackListExample();
      case 'ImUikitContact':
        return const ImUikitContactExample();
      case 'ImUikitGroup':
        return const ImUikitGroupExample();
      case 'ImUikitGroupProfile':
        return const ImUikitGroupProfileExample();
      case 'ImUikitNewContact':
        return const ImUikitNewContactExample();
      case 'ImUikitSearch':
        return const ImUikitSearchExample();
    }
  }

  openExamplePage(String apiName) {
    if (apiConfig.contains(apiName)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(title: Text(apiName)),
            body: getAPIWidget(apiName),
          ),
        ),
      );
    } else {
      print("no such ket");
    }
  }

  List<String> apiConfig = [
    "ImUikitConversation",
    "ImUikitChat",
    "ImUikitProfile",
    "TIMUIKitAddFriend",
    "ImUikitAddGroup",
    "ImUikitBlackList",
    "ImUikitContact",
    "ImUikitGroup",
    "ImUikitGroupProfile",
    "ImUikitNewContact",
    "ImUikitSearch",
  ];

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Center(
          // Center is a layout widget. It takes a single child and positions it
          // in the middle of the parent.
          child: Column(
            children: apiConfig
                .map(
                  (e) => Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            openExamplePage(e);
                          },
                          child: Text(e),
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
