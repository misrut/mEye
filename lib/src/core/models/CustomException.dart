class CustomException {
  final String errorCode;
  final String message;

  CustomException({
    required this.errorCode,
    this.message = 'Something went wrong!',
  });
}
