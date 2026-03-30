abstract class IMiReportingRepository {
  Future<void> reportError(
    dynamic error, {
    StackTrace? stackTrace,
    bool fatal = false,
  });

  Future<void> log(String message);
}
