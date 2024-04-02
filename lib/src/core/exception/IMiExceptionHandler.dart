abstract class IMiExceptionHandler {
  String get statusCodeKey;
  String get statusMessageKey;
  String get successCode;
  String get errorCode;

  void handleErrorResponse(Map<String, dynamic>? data);
}
