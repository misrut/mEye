import 'package:misrut_core/src/core/models/MiException.dart';

class DoNothingException extends MiException {
  DoNothingException({
    String? errorCode,
    String? message, 
    Object? data,
  }) : super(
          errorCode: errorCode ?? 'UI-000',
          message: message ?? "Do Nothing",
          data: data,
        );
}
