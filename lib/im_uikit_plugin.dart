export 'package:im_sdk_plugin/im_sdk_plugin.dart';
// Sticker
export 'package:tim_ui_kit_sticker_plugin/tim_ui_kit_sticker_plugin.dart';

// Widgets
export 'package:im_uikit_plugin/ui/views/im_uikit_conversation/im_uikit_conversation.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_chat.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_profile/im_uikit_profile.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_profile/widget/im_uikit_operation_item.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_contact/im_uikit_contact.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_group/im_uikit_group.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_black_list/im_uikit_black_list.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_new_contact/im_uikit_new_contact.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_new_contact/im_uikit_unread_count.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_group_profile/im_uikit_group_profile.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_list/im_uikit_chat_history_message_list_item.dart';
export 'package:im_uikit_plugin/ui/widgets/unread_message.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_add_friend/im_uikit_add_friend.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_add_group/im_uikit_add_group.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_text_field/im_uikit_more_panel.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_search/im_uikit_search.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_search/im_uikit_search_msg_detail.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_text_field/im_uikit_text_field_controller.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_app_bar/im_uikit_appbar.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_message_list/im_uikit_chat_history_message_list.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_text_field/im_uikit_text_field.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_group/im_uikit_group_application_list.dart';
export 'package:im_uikit_plugin/ui/widgets/link_preview/models/link_preview_content.dart';
export 'package:im_uikit_plugin/ui/widgets/column_menu.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_profile/widget/im_uikit_profile_userinfo_card/im_uikit_profile_userinfo_card.dart';
export 'package:im_uikit_plugin/ui/views/im_uikit_conversation/im_ui_kit_conversation_total_unread.dart';

// Enum
export 'package:im_uikit_plugin/ui/theme/im_uikit_message_theme.dart';

// Controller
export 'package:im_uikit_plugin/ui/controller/im_uikit_profile_controller.dart';

// Config
export 'package:im_uikit_plugin/ui/views/im_uikit_chat/im_uikit_chat_config.dart';
export 'package:permission_handler/permission_handler.dart';

// Utils
export 'package:im_uikit_plugin/ui/utils/common_utils.dart';
export 'package:tencent_cloud_uikit_core/tencent_cloud_uikit_core.dart';



import 'package:im_sdk_plugin/im_sdk_plugin.dart';
import 'package:im_sdk_plugin/manager/im_manager.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';



class IMUIKitCore {
  static CoreServicesImpl getInstance() {
    setupServiceLocator();
    return serviceLocator<CoreServicesImpl>();
  }

  static IMManager getSDKInstance() {
    return ImSDKPlugin.imManager;
  }
}
