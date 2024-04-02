import 'package:misrut_core/src/core/models/MiException.dart';

class ValidationException extends MiException {
  ValidationException({
    String message = "Validation Failed!", 
    Object? data,
  }) : super(
          errorCode: 'UI-003',
          message: message,
          data: data,
        );
}
