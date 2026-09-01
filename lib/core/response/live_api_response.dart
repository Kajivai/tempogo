class LiveApiResponse<T> {
  final bool success;
  final String message;
  final String role;
  final T? data;
  final String type;

  LiveApiResponse({
    required this.success,
    required this.message,
    required this.type,
    required this.role,
    this.data,
  });
}
