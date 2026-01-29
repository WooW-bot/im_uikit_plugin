import 'package:im_sdk_plugin/im_sdk_plugin.dart';

class ImUikitChatUtils {
  static String? getMessageIDWithinIndex(
    List<ImMessage?> messageList,
    int index,
  ) {
    if (messageList[index]!.elemType == 11) {
      if (index > 0) {
        return getMessageIDWithinIndex(messageList, index - 1);
      }
    }
    return messageList[index]!.msgID;
  }
}
