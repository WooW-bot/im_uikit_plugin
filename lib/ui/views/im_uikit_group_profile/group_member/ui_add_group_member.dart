import 'package:flutter/material.dart';
import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_state.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';
import 'package:im_uikit_plugin/theme/ui_theme.dart';
import 'package:im_uikit_plugin/ui/utils/screen_utils.dart';
import 'package:im_uikit_plugin/ui/widgets/contact_list.dart';
import 'package:tencent_chat_i18n_tool/tencent_chat_i18n_tool.dart';

GlobalKey<_AddGroupMemberPageState> addGroupMemberKey = GlobalKey();

class AddGroupMemberPage extends StatefulWidget {
  final UiGroupProfileModel model;
  final VoidCallback? onClose;

  const AddGroupMemberPage({super.key, required this.model, this.onClose});

  @override
  State<StatefulWidget> createState() => _AddGroupMemberPageState();
}

class _AddGroupMemberPageState extends ImUikitState<AddGroupMemberPage> {
  List<ImFriendInfo> selectedContacts = [];

  void submitAdd() async {
    if (selectedContacts.isNotEmpty) {
      final userIDs = selectedContacts.map((e) => e.toId).toList();
      await widget.model.inviteUserToGroup(userIDs);
      widget.onClose ?? Navigator.pop(context);
    }
  }

  @override
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    final UiTheme theme = value.theme;

    return UikitScreenUtils.getDeviceWidget(
      context: context,
      desktopWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ContactList(
          bgColor: theme.wideBackgroundColor,
          groupMemberList: widget.model.groupMemberList,
          contactList: widget.model.contactList,
          isCanSelectMemberItem: true,
          onSelectedMemberItemChange: (selectedMember) {
            selectedContacts = selectedMember;
          },
        ),
      ),
      defaultWidget: Scaffold(
        appBar: AppBar(
          title: Text(
            TIM_t("添加群成员"),
            style: TextStyle(color: theme.appbarTextColor, fontSize: 17),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                submitAdd();
              },
              child: Text(
                TIM_t("确定"),
                style: TextStyle(color: theme.appbarTextColor, fontSize: 16),
              ),
            ),
          ],
          shadowColor: theme.weakDividerColor,
          backgroundColor: theme.appbarBgColor ?? theme.primaryColor,
          iconTheme: IconThemeData(color: theme.appbarTextColor),
        ),
        body: ContactList(
          groupMemberList: widget.model.groupMemberList,
          contactList: widget.model.contactList,
          isCanSelectMemberItem: true,
          onSelectedMemberItemChange: (selectedMember) {
            selectedContacts = selectedMember;
          },
        ),
      ),
    );
  }
}
