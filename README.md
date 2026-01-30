# im_uikit_plugin

Chat UIKit Flutter 插件，提供了一套完整的 UI 组件和业务逻辑，用于在您的 Flutter 应用中实现即时通信功能。

## 功能

本插件提供了一系列功能，帮助您构建功能齐备的聊天应用：

*   **会话列表**：由 `ImUikitConversation` 管理。
*   **聊天界面**：由 `ImUikitChat` 管理的全功能聊天页面。
*   **用户资料**：使用 `ImUikitProfile` 查看和管理用户资料。
*   **群组管理**：
    *   创建群组 (`ImUikitAddGroup`)。
    *   群资料 (`ImUikitGroupProfile`)。
    *   群列表 (`ImUikitGroup`)。
*   **联系人管理**：
    *   联系人列表 (`ImUikitContact`)。
    *   添加好友 (`TIMUIKitAddFriend`)。
    *   新联系人申请 (`ImUikitNewContact`)。
    *   黑名单管理 (`ImUikitBlackList`)。
*   **搜索**：全局搜索功能 (`ImUikitSearch`)。

## 安装

将以下内容添加到您的 `pubspec.yaml` 文件中：

```yaml
dependencies:
  im_uikit_plugin:
    path: ../im_uikit_plugin # 请根据实际情况调整路径或使用 git/hosted 依赖
```

## 快速开始

### 初始化

在您的应用入口或初始 Widget 中初始化 `IMUIKitCore` 实例。

```dart
import 'package:im_uikit_plugin/im_uikit_plugin.dart';
// ...

CoreServicesImpl timCoreInstance = IMUIKitCore.getInstance();

initTIMUIKIT() async {
  // 请替换为您实际的 SDKAppID
  int sdkappid = 1600115754; 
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
}
```

### 登录

初始化完成后，使用您的 UserID 和 UserSig 登录。

```dart
login() async {
  String userid = "your_user_id";
  String usersig = "your_user_sig";
  
  ImCallback res = await timCoreInstance.login(
    userID: userid,
    userSig: usersig,
  );
  
  if (res.code == 0) {
      print("登录成功");
  } else {
      print("登录失败: ${res.desc}");
  }
}
```

## 使用指南

您可以使用提供的 Widget 来构建您的 UI。例如，显示会话列表：

```dart
import 'package:im_uikit_plugin/im_uikit_plugin.dart';

class MyConversationPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("会话列表")),
      body: const ImUikitConversationExample(), // 使用提供的 Widget
    );
  }
}
```

请参考 `example` 目录下的示例应用，了解如何集成所有组件。
