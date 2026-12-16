/// Thrown for problems the user can fix (shown as-is in a snackbar or under a field).
class AppError implements Exception {
  AppError(this.message);
  final String message;
  @override
  String toString() => message;
}
