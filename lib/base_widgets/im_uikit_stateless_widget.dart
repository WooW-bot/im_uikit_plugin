import 'package:flutter/material.dart';
import 'package:im_uikit_plugin/base_widgets/im_stateless_widget.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_base.dart';
import 'package:im_uikit_plugin/base_widgets/im_uikit_callback.dart';
import 'package:im_uikit_plugin/data_services/core/core_services_implements.dart';
import 'package:im_uikit_plugin/data_services/services_locatar.dart';
import 'package:im_uikit_plugin/theme/ui_theme_view_model.dart';
import 'package:provider/provider.dart';

class ImUikitStatelessWidget extends ImStatelessWidget {
  final CoreServicesImpl _coreServices = serviceLocator<CoreServicesImpl>();

  ImUikitStatelessWidget({super.key});

  @override
  void onImCallback(ImUikitCallback callbackValue) {
    super.onImCallback(callbackValue);
    _coreServices.callOnCallback(callbackValue);
  }

  @override
  Widget imBuild(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: serviceLocator<UiThemeViewModel>()),
      ],
      builder: (BuildContext context, Widget? w) {
        final theme = Provider.of<UiThemeViewModel>(context).theme;
        final value = UikitBuildValue(theme: theme);
        return uiBuild(context, value);
      },
    );
  }

  @required
  Widget uiBuild(BuildContext context, UikitBuildValue value) {
    return Container();
  }
}
