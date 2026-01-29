import 'package:im_uikit_plugin/import_proxy/import_proxy.dart';
import 'package:flutter_plugin_record_plus/flutter_plugin_record.dart';

class NativeImport implements ImportProxy {
  @override
  FlutterPluginRecord? getFlutterPluginRecord() {
    return FlutterPluginRecord();
  }
}

ImportProxy getImportProxy() => NativeImport();
