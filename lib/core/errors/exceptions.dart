/// Thrown by the data source when a local (Hive) operation fails.
class CacheException implements Exception {
  const CacheException([this.message = 'A local storage error occurred']);

  final String message;

  @override
  String toString() => 'CacheException: $message';
}
