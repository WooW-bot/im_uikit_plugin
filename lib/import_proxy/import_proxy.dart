import 'package:im_uikit_plugin/import_proxy/general.dart';

abstract class ImportProxy {
  getFlutterPluginRecord();

  factory ImportProxy() => getImportProxy();
}
