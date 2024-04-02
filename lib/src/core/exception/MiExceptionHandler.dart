import 'package:misrut_core/src/core/exception/IMiExceptionHandler.dart';

class MiExceptionHandler implements IMiExceptionHandler {
  const MiExceptionHandler();

  @override
  String get statusCodeKey => 'STATUS_CODE';

  @override
  String get statusMessageKey => 'STATUS_MESSAGE';

  @override
  String get successCode => 'MIS-200';
  
  @override
  String get errorCode => '';

  @override
  void handleErrorResponse(Map<String, dynamic>? data) {
    
  }
}