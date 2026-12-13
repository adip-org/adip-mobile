/// Failure categories shared by every repository
/// (docs/contracts/mobile-contracts.md §2). Screens switch on [kind];
/// they never see Dio types.
enum FailureKind {
  validation,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  tooLarge,
  unsupportedMedia,
  rateLimited,
  unavailable,
  unknown,
}

class AppFailure implements Exception {
  const AppFailure(
    this.kind, {
    this.code,
    this.message,
    this.fieldErrors = const {},
    this.requestId,
  });

  const AppFailure.unavailable() : this(FailureKind.unavailable);
  const AppFailure.unknown() : this(FailureKind.unknown);

  final FailureKind kind;

  /// Server error code, e.g. `INVALID_CREDENTIALS`, when the server sent one.
  final String? code;

  /// Human-readable server message, when the server sent one.
  final String? message;

  /// Field name → messages, for 400 responses.
  final Map<String, List<String>> fieldErrors;

  /// Server correlation ID, safe to show or log.
  final String? requestId;

  @override
  String toString() => 'AppFailure($kind, code: $code, requestId: $requestId)';
}
