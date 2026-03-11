class ServerException implements Exception {
  final String message;

  ServerException({this.message = 'An error occurred on the server.'});

  @override
  String toString() => 'ServerException: $message';
}

class NetworkException implements Exception {
  final String message;

  NetworkException({this.message = 'No internet connection.'});

  @override
  String toString() => 'NetworkException: $message';
}
