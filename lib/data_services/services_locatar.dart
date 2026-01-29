import 'package:get_it/get_it.dart';
import 'package:im_uikit_plugin/business_logic/listener_model/ui_group_listener_model.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_chat_model_tools.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_chat_global_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_conversation_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_friendship_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_search_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_self_info_view_model.dart';
import 'package:im_uikit_plugin/business_logic/view_models/ui_setting_model.dart';
import 'package:im_uikit_plugin/data_services/conversation/conversation_services.dart';
import 'package:im_uikit_plugin/data_services/conversation/conversation_services_implements.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/friendship/friendship_services.dart';
import 'package:im_uikit_plugin/data_services/friendship/friendship_services_implements.dart';
import 'package:im_uikit_plugin/data_services/group/group_services.dart';
import 'package:im_uikit_plugin/data_services/group/group_services_implement.dart';
import 'package:im_uikit_plugin/data_services/message/message_service_implement.dart';
import 'package:im_uikit_plugin/data_services/message/message_services.dart';
import 'package:im_uikit_plugin/theme/ui_theme_view_model.dart';

final serviceLocator = GetIt.instance;
bool isInitialized = false;

void setupServiceLocator() {
  if (!isInitialized) {
    // setting
    serviceLocator.registerSingleton<UiSettingModel>(UiSettingModel());

    // services
    serviceLocator.registerSingleton<CoreServicesImpl>(CoreServicesImpl());
    serviceLocator.registerSingleton<UiSelfInfoViewModel>(
      UiSelfInfoViewModel(),
    );
    serviceLocator.registerSingleton<ConversationService>(
      ConversationServicesImpl(),
    );
    serviceLocator.registerSingleton<MessageService>(MessageServiceImpl());
    serviceLocator.registerSingleton<FriendshipServices>(
      FriendshipServicesImpl(),
    );
    serviceLocator.registerSingleton<GroupServices>(GroupServicesImpl());

    // view models
    serviceLocator.registerSingleton<UiChatGlobalModel>(UiChatGlobalModel());
    serviceLocator.registerSingleton<UiChatModelTools>(UiChatModelTools());
    serviceLocator.registerSingleton<UiConversationViewModel>(
      UiConversationViewModel(),
    );
    serviceLocator.registerSingleton<UiFriendshipViewModel>(
      UiFriendshipViewModel(),
    );
    serviceLocator.registerSingleton<UiThemeViewModel>(UiThemeViewModel());
    serviceLocator.registerSingleton<UiSearchViewModel>(UiSearchViewModel());

    // listener models
    serviceLocator.registerSingleton<UiGroupListenerModel>(
      UiGroupListenerModel(),
    );
    isInitialized = true;
  }
}
