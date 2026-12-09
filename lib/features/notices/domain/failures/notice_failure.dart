/// Why a notice request failed, in terms the UI can act on.
///
/// The repository turns every low-level error (Dio, parsing, storage) into one
/// of these, so screens never see or show a raw exception message.
sealed class NoticeFailure implements Exception {
  const NoticeFailure();
}

/// The device is offline or the server could not be reached.
final class NetworkFailure extends NoticeFailure {
  const NetworkFailure();
}

/// The server answered with an error, or the answer could not be read.
final class ServerFailure extends NoticeFailure {
  const ServerFailure();
}
