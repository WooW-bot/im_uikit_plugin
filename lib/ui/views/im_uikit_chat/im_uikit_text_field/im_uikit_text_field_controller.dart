import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';

enum ActionType {
  hideAllPanel,
  longPressToAt,
  setTextField,
  requestFocus,
  handleAtMember,
}

class ImUikitInputTextFieldController extends ChangeNotifier {
  TextEditingController? textEditingController = TextEditingController();
  ActionType? actionType;
  String? atUserName;
  String? atUserID;
  String inputText = "";
  ImGroupMemberFullInfo? groupMemberFullInfo;

  ImUikitInputTextFieldController([TextEditingController? controller]) {
    if (controller != null) {
      textEditingController = controller;
    }
  }

  /// text field unfocused and hide all panel
  hideAllPanel() {
    actionType = ActionType.hideAllPanel;
    notifyListeners();
  }

  longPressToAt(String? userName, String? userID) {
    actionType = ActionType.longPressToAt;
    atUserName = userName;
    atUserID = userID;
    notifyListeners();
  }

  setTextField(String text) {
    inputText = text;
    actionType = ActionType.setTextField;
    notifyListeners();
  }

  requestFocus() {
    actionType = ActionType.requestFocus;
    notifyListeners();
  }

  handleAtMember(ImGroupMemberFullInfo? memberInfo) {
    actionType = ActionType.handleAtMember;
    groupMemberFullInfo = memberInfo;
    notifyListeners();
  }
}
