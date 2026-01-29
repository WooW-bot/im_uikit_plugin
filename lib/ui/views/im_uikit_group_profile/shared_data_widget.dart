import 'package:flutter/cupertino.dart';
import 'package:im_uikit_plugin/business_logic/separate_models/ui_group_profile_model.dart';

class SharedDataWidget extends InheritedWidget {
  final UiGroupProfileModel model;

  const SharedDataWidget({
    super.key,
    required super.child,
    required this.model,
  });

  // Define a method to get the shared data from sub-tree
  static SharedDataWidget? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SharedDataWidget>();
  }

  @override
  bool updateShouldNotify(covariant SharedDataWidget oldWidget) {
    return oldWidget.model != model;
  }
}
