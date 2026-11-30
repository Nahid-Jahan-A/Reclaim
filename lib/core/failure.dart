enum FailureKind {
  validation,
  notFound,
  conflict,
  storage,
  platformFailure,
  permissionDenied,
  unsupported,
}

class AppFailure implements Exception {
  const AppFailure(this.kind, this.message);
  final FailureKind kind;
  final String message;
}
