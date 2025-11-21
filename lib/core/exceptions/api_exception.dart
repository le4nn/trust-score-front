/// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  final bool requiresSubscription;

  ApiException(this.message, {this.requiresSubscription = false});

  @override
  String toString() => message;
}
