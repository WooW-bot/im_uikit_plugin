class ErrorMessageConverter {
  static Map<int, String> errorCodeMap = {
    10007: "操作权限不足",
    20007: "发送单聊消息，被对方拉黑，禁止发送。",
    30010: "您的好友数已达系统上限",
    30014: "对方的好友数已达系统上限",
    30015: "对方已是您的好友",
    30515: "被加好友在自己的黑名单中",
    30516: "对方已禁止加好友",
    30525: "您已被被对方设置为黑名单",
    30539: "等待好友审核同意",
  };

  static String getErrorMessage(int code) {
    return errorCodeMap[code] ?? "";
  }
}
