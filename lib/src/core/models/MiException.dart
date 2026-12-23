class MiException {
  final String errorCode;
  final String message;
  final Object? data;

  MiException({
    required this.errorCode,
    this.message = 'Something went wrong!',
    this.data,
  });

  factory MiException.somethingWentWrong() {
    return MiException(
      errorCode: 'INTERNAL-MIS-00',
      message: 'Something went wrong',
    );
  }
}
