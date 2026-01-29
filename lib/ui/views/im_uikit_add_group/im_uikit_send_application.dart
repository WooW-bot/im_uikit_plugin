import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/life_cycle/add_group_life_cycle.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/group/group_services.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/widgets/avatar.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

class SendJoinGroupApplication extends StatefulWidget {
  final ImGroupInfo groupInfo;
  final AddGroupLifeCycle? lifeCycle;

  const SendJoinGroupApplication({
    super.key,
    required this.groupInfo,
    this.lifeCycle,
  });

  @override
  State<StatefulWidget> createState() => _SendJoinGroupApplicationState();
}

class _SendJoinGroupApplicationState
    extends ImUikitState<SendJoinGroupApplication> {
  final TextEditingController _verficationController = TextEditingController();
  final GroupServices _groupServices = serviceLocator<GroupServices>();
  final CoreServicesImpl _coreServicesImpl = serviceLocator<CoreServicesImpl>();

  @override
  void initState() {
    super.initState();
    final loginUserInfo = _coreServicesImpl.loginUserInfo;
    final option1 = loginUserInfo?.nickName ?? loginUserInfo?.userId;
    _verficationController.text = TIM_t_para("我是: {{option1}}", "我是: $option1")(
      option1: option1,
    );
  }

  Future<ImCallback?> addGroup(String groupID, String message) async {
    if (widget.lifeCycle?.shouldAddGroup != null &&
        await widget.lifeCycle!.shouldAddGroup(groupID, message, context) ==
            false) {
      return null;
    }
    return _groupServices.joinGroup(groupID: groupID, message: message);
  }

  String _getGroupType(String type) {
    String groupTypeRes;
    var groupType = GroupType.fromValue(type);
    switch (groupType) {
      case GroupType.avChatRoom:
        groupTypeRes = TIM_t("聊天室");
        break;
      case GroupType.meeting:
        groupTypeRes = TIM_t("会议群");
        break;
      case GroupType.public:
        groupTypeRes = TIM_t("公开群");
        break;
      case GroupType.work:
        groupTypeRes = TIM_t("工作群");
        break;
      case GroupType.community:
        groupTypeRes = TIM_t("社群");
        break;
    }
    return groupTypeRes;
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    final faceUrl = widget.groupInfo.faceUrl ?? "";
    final groupID = widget.groupInfo.groupID;
    final showName = widget.groupInfo.groupName ?? groupID;
    final option1 = _getGroupType(widget.groupInfo.groupType);

    Widget sendGroupApplicationBody() {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: theme.white,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              margin: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    margin: const EdgeInsets.only(right: 12),
                    child: Avatar(faceUrl: faceUrl, showName: showName),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        showName,
                        style: TextStyle(
                          color: theme.darkTextColor,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "ID: $groupID",
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.weakTextColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        TIM_t_para("群类型: {{option1}}", "群类型: $option1")(
                          option1: option1,
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.weakTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: Text(
                TIM_t("填写验证信息"),
                style: TextStyle(fontSize: 16, color: theme.weakTextColor),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 6, bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: theme.white,
              child: TextField(
                maxLines: 4,
                controller: _verficationController,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: theme.textgrey),
                  hintText: '',
                ),
              ),
            ),
            Container(
              color: theme.white,
              width: double.infinity,
              margin: const EdgeInsets.only(top: 10),
              child: TextButton(
                onPressed: () async {
                  final addWording = _verficationController.text;
                  final res = await addGroup(groupID, addWording);
                  if (res?.code == 0) {
                    onImCallback(
                      ImUikitCallback(
                        type: CallbackType.info,
                        infoRecommendText: TIM_t("群申请已发送"),
                        infoCode: 6660201,
                      ),
                    );
                  }
                },
                child: Text(TIM_t("发送")),
              ),
            ),
          ],
        ),
      );
    }

    return UikitScreenUtils.getDeviceWidget(
      context: context,
      desktopWidget: sendGroupApplicationBody(),
      defaultWidget: Scaffold(
        appBar: AppBar(
          title: Text(
            TIM_t("进群申请"),
            style: TextStyle(color: theme.appbarTextColor, fontSize: 17),
          ),
          shadowColor: theme.white,
          backgroundColor: theme.appbarBgColor ?? theme.primaryColor,
          iconTheme: IconThemeData(color: theme.appbarTextColor),
        ),
        body: sendGroupApplicationBody(),
      ),
    );
  }
}
