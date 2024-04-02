import 'package:misrut_core/src/core/models/MiException.dart';

class SnackbarException extends MiException {
  SnackbarException({
    String? errorCode,
    required String message, 
    Object? data,
  }) : super(
          errorCode: errorCode ?? 'UI-002',
          message: message,
          data: data,
        );
}
