enum CallbackType { apiError, flutterError, info }

class ImUikitCallback {
  CallbackType? type;
  String? errorMsg;
  int? errorCode;
  StackTrace? stackTrace;
  Object? catchError;
  int? infoCode;
  String? infoRecommendText;

  ImUikitCallback({
    this.catchError,
    this.infoRecommendText,
    this.errorMsg,
    this.errorCode,
    this.stackTrace,
    this.infoCode,
    this.type,
  });
}
