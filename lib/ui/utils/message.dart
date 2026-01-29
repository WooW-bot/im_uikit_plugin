import 'package:collection/collection.dart';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/constants/history_message_constant.dart';
import 'package:im_uikit_plugin/ui/constants/time.dart';
import 'package:im_uikit_plugin/ui/utils/common_utils.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class MessageUtils {
  // 判断CallingData的方式和Trtc的方法一致
  static isCallingData(String data) {
    try {
      Map<String, dynamic> customMap = jsonDecode(data);
      if (customMap.containsKey('businessID') && customMap['businessID'] == 1) {
        return true;
      }
    } catch (e) {
      Logger.info("isCallingData json parse error");
      return false;
    }
    return false;
  }

  // 是否是群组TRTC信息
  static isGroupCallingMessage(ImMessage message) {
    final isGroup = message.groupID != null;
    final isCustomMessage = message.elemType == MessageElemType.custom.value;
    if (isCustomMessage) {
      final customElemData = message.customElem?.data ?? "";
      return isCallingData(customElemData) && isGroup;
    }
    return false;
  }

  static String getCustomGroupCreatedOrDismissedString(ImMessage message) {
    try {
      final isGroup = message.groupID != null;
      final isCustomMessage = message.elemType == MessageElemType.custom.value;
      if (isCustomMessage && isGroup) {
        final data = message.customElem?.data ?? "";
        Map<String, dynamic> customMap = jsonDecode(data);
        if (customMap.containsKey('businessID') &&
            customMap['businessID'] == "group_create") {
          final content = "${customMap['opUser']}${customMap['content']}";
          return content;
        }
        return "";
      }
      return "";
    } catch (e) {
      Logger.info("getCustomGroupCreatedOrDismissedString json parse error");
      return "";
    }
  }

  static Future<String> _getGroupChangeType(
    ImGroupChangeInfo info,
    List<ImGroupMemberFullInfo?> groupMemberList,
  ) async {
    final type = GroupChangeInfoType.fromValue(info.type);
    var value = info.value;
    String s = '群资料信息';
    switch (type) {
      case GroupChangeInfoType.custom:
        s = "自定义字段";
        break;
      case GroupChangeInfoType.faceUrl:
        s = "群头像";
        break;
      case GroupChangeInfoType.introduction:
        s = "群简介";
        break;
      case GroupChangeInfoType.name:
        s = "群名称";
        break;
      case GroupChangeInfoType.notification:
        s = "群公告";
        break;
      case GroupChangeInfoType.owner:
        s = "群主";
        final ImGroupMemberFullInfo? groupMemberInfo = groupMemberList
            .firstWhereOrNull((element) => element?.userID == value);
        if (groupMemberInfo != null) {
          value =
              CommonUtils.checkString(groupMemberInfo.friendRemark) ??
              CommonUtils.checkString(groupMemberInfo.nameCard) ??
              CommonUtils.checkString(groupMemberInfo.nickName) ??
              CommonUtils.checkString(groupMemberInfo.userID);
        } else {
          final res = await ImSDKPlugin.imManager.getUsersInfo(
            userIDList: [value ?? ""],
          );
          if (res.code == 0) {
            final List<ImUserFullInfo> data = res.data ?? [];
            if (data.isNotEmpty) {
              final firstPerson = data[0];
              value =
                  CommonUtils.checkString(firstPerson.nickName) ??
                  CommonUtils.checkString(firstPerson.userId);
            }
          }
        }
        break;
      case GroupChangeInfoType.shutUpAll:
        s = "全员禁言状态";
        break;
      case GroupChangeInfoType.receiveMessageOpt:
        s = "消息接收方式";
        break;
      case GroupChangeInfoType.groupAddOpt:
        s = "加群方式";
        break;
      default:
    }

    final String option8 = s;
    if (value != null && value.isNotEmpty) {
      return TIM_t_para("{{option8}}为 ", "$option8为 ")(option8: option8) +
          value;
    } else {
      return option8;
    }
  }

  static String? _getOpUserNick(ImGroupMemberInfo? opUser) {
    if (opUser == null) {
      return "";
    }
    return CommonUtils.checkString(opUser.friendRemark) ??
        CommonUtils.checkString(opUser.nickName) ??
        CommonUtils.checkString(opUser.userID);
  }

  static String? _getMemberNickName(ImGroupMemberInfo e) {
    final friendRemark = e.friendRemark;
    final nameCard = e.nameCard;
    final nickName = e.nickName;
    final userID = e.userID;

    if (friendRemark != null && friendRemark != "") {
      return friendRemark;
    } else if (nameCard != null && nameCard != "") {
      return nameCard;
    } else if (nickName != null && nickName != "") {
      return nickName;
    } else {
      return userID;
    }
  }

  static Future<String> groupTipsMessageAbstract(
    ImGroupTipsElem groupTipsElem,
    List<ImGroupMemberFullInfo?> groupMemberList,
  ) async {
    String displayMessage;
    final operationType = GroupTipsType.fromValue(groupTipsElem.type);
    final operationMember = groupTipsElem.opMember;
    final memberList = groupTipsElem.memberList;
    final opUserNickName = _getOpUserNick(operationMember);
    switch (operationType) {
      case GroupTipsType.groupInfoChange:
        final String? option7 = opUserNickName ?? "";
        final groupChangeInfoList = groupTipsElem.groupChangeInfoList ?? [];
        String changedInfoString = "";
        bool changedValue = false;
        for (ImGroupChangeInfo? element in groupChangeInfoList) {
          final newText = await _getGroupChangeType(element!, groupMemberList);
          changedInfoString +=
              (changedInfoString.isEmpty ? "" : " / ") + newText;
          changedValue = element!.boolValue ?? false;
        }
        if (changedInfoString.isEmpty) {
          changedInfoString = "群资料";
        }
        if (changedInfoString == "全员禁言状态") {
          changedInfoString = "全员禁言";
          displayMessage = changedValue == false
              ? TIM_t_para("{{option7}} 取消", "$option7 取消")(option7: option7) +
                    changedInfoString
              : TIM_t_para("{{option7}} 开启", "$option7 开启")(option7: option7) +
                    changedInfoString;
        } else {
          displayMessage =
              TIM_t_para("{{option7}}修改", "$option7修改")(option7: option7) +
              changedInfoString;
        }
        break;
      case GroupTipsType.quit:
        final String? option6 = opUserNickName ?? "";
        displayMessage = TIM_t_para("{{option6}}退出群聊", "$option6退出群聊")(
          option6: option6,
        );
        break;
      case GroupTipsType.invite:
        final option5 = memberList!
            .map((e) => _getMemberNickName(e!).toString())
            .join("、");
        final inviteUser = _getOpUserNick(operationMember);
        displayMessage =
            '$inviteUser' +
            TIM_t_para("邀请{{option5}}加入群组", "邀请$option5加入群组")(option5: option5);
        break;
      case GroupTipsType.kicked:
        final option4 = memberList!
            .map((e) => _getMemberNickName(e!).toString())
            .join("、");
        final kickUser = _getOpUserNick(operationMember);
        displayMessage =
            '$kickUser' +
            TIM_t_para("将{{option4}}踢出群组", "将$option4踢出群组")(option4: option4);
        break;
      case GroupTipsType.join:
        final option3 = memberList!
            .map((e) => _getMemberNickName(e!).toString())
            .join("、");
        displayMessage = TIM_t_para("用户{{option3}}加入了群聊", "用户$option3加入了群聊")(
          option3: option3,
        );
        break;
      case GroupTipsType.memberInfoChange:
        displayMessage = groupTipsElem.memberList!
            .map((e) {
              final changedMember = groupTipsElem.memberChangeInfoList!
                  .firstWhere((element) => element!.userID == e!.userID);
              final isMute = changedMember!.muteTime != 0;
              final option2 = _getMemberNickName(e!);
              final displayMessage = isMute ? "禁言" : "解除禁言";
              return TIM_t_para("{{option2}} 被", "$option2 被")(
                    option2: option2,
                  ) +
                  displayMessage;
            })
            .join("、");
        break;
      case GroupTipsType.setAdmin:
        final adminMember = memberList!
            .map((e) => _getMemberNickName(e!).toString())
            .join("、");
        final opMember = _getOpUserNick(operationMember);
        final option1 = adminMember;
        displayMessage =
            '$opMember' +
            TIM_t_para("将 {{option1}} 设置为管理员", "将 $option1 设置为管理员")(
              option1: option1,
            );
        break;
      case GroupTipsType.cancelAdmin:
        final adminMember = memberList!
            .map((e) => _getMemberNickName(e!).toString())
            .join("、");
        final opMember = _getOpUserNick(operationMember);
        final option1 = adminMember;
        displayMessage =
            '$opMember' +
            TIM_t_para("将 {{option1}} 取消管理员", "将 $option1 取消管理员")(
              option1: option1,
            );
        break;
      default:
        final String option2 = operationType.toString();
        displayMessage = TIM_t_para("系统消息 {{option2}}", "系统消息 $option2")(
          option2: option2,
        );
        break;
    }
    return displayMessage;
  }

  static String formatVideoTime(int time) {
    List<int> times = [];
    if (time <= 0) return '0:01';
    if (time >= TimeConst.DAY_SEC) return '1d+';
    for (int idx = 0; idx < TimeConst.SEC_SERIES.length; idx++) {
      int sec = TimeConst.SEC_SERIES[idx];
      if (time >= sec) {
        times.add((time / sec).floor());
        time = time % sec;
      } else if (idx > 0) {
        times.add(0);
      }
    }
    times.add(time);
    String formatTime = times[0].toString();
    for (int idx = 1; idx < times.length; idx++) {
      if (times[idx] < 10) {
        formatTime += ':0${times[idx].toString()}';
      } else {
        formatTime += ':${times[idx].toString()}';
      }
    }
    return formatTime;
  }

  static String handleCustomMessageString(ImMessage message) {
    return "消息";
  }

  static Widget wrapMessageTips(Widget child, UiTheme? theme) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 30),
      child: child,
    );
  }

  static String getAbstractMessageAsync(
    ImMessage message,
    List<ImGroupMemberFullInfo?> groupMemberList,
  ) {
    final msgType = MessageElemType.fromValue(message.elemType);
    switch (msgType) {
      case MessageElemType.custom:
        return handleCustomMessageString(message);
      case MessageElemType.sound:
        return "[语音]";
      case MessageElemType.text:
        return message.textElem!.text as String;
      case MessageElemType.face:
        return "[表情]";
      case MessageElemType.file:
        final String? option2 = message.fileElem!.fileName ?? "";
        return TIM_t_para("[文件] {{option2}}", "[文件] $option2")(
          option2: option2,
        );
      case MessageElemType.groupTips:
        return "群提示";
      case MessageElemType.image:
        return "[图片]";
      case MessageElemType.video:
        return "[视频]";
      case MessageElemType.location:
        return "[位置]";
      case MessageElemType.merger:
        return "[聊天记录]";
      default:
        return "未知消息";
    }
  }

  static ImImage? getImageFromImgList(
    List<ImImage?>? list,
    List<String> order,
  ) {
    ImImage? img;
    try {
      for (String type in order) {
        img = list?.firstWhere(
          (e) => e?.type == HistoryMessageDartConstant.V2_TIM_IMAGE_TYPES[type],
          orElse: () => null,
        );
      }
    } catch (e) {
      Logger.info('getImageFromImgList error ${e.toString()}');
    }
    return img;
  }

  static String getDisplayName(ImMessage message) {
    final friendRemark = message.friendRemark ?? "";
    final nameCard = message.nameCard ?? "";
    final nickName = message.nickName ?? "";
    final sender = message.sender ?? "";
    final displayName = friendRemark.isNotEmpty
        ? friendRemark
        : nameCard.isNotEmpty
        ? nameCard
        : nickName.isNotEmpty
        ? nickName
        : sender;
    return displayName.toString();
  }

  static Future<ImValueCallback<ImMessage>?> handleMessageError(
    Future<ImValueCallback<ImMessage>?> fun,
    BuildContext context,
  ) async {
    final res = await fun;
    return handleMessageErrorCode(res, context);
  }

  static ImValueCallback<ImMessage>? handleMessageErrorCode(
    ImValueCallback<ImMessage>? sendMsgRes,
    BuildContext context,
  ) {
    if (sendMsgRes == null) return null;

    return sendMsgRes;
  }
}
