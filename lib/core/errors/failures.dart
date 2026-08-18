/// Base type for recoverable errors surfaced to the presentation layer.
abstract class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A failure originating from local persistence (Hive).
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not access local data']);
}
