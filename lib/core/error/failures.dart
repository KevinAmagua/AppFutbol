class ApiFailure implements Exception {
  const ApiFailure({
    required this.message,
    required this.errorType,
    this.statusCode,
  });

  final String message;
  final String errorType;
  final int? statusCode;

  @override
  String toString() => message;
}
