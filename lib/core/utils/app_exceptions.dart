/// Typed failures that repositories throw and Cubits translate into UI states.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class OfflineException extends AppException {
  const OfflineException([
    super.message = "You're offline. Please check your connection and try again.",
  ]);
}

class InvalidCredentialsException extends AppException {
  const InvalidCredentialsException([
    super.message = 'Email or password is incorrect. Please check your details and try again.',
  ]);
}

class EmailAlreadyUsedException extends AppException {
  const EmailAlreadyUsedException([
    super.message = 'An account with this email already exists. Try logging in instead.',
  ]);
}

class SessionExpiredException extends AppException {
  const SessionExpiredException([
    super.message = 'Your session has expired. Please log in again.',
  ]);
}

class PermissionDeniedException extends AppException {
  const PermissionDeniedException(super.message, {this.permanent = false});

  /// true when the user must enable the permission from system settings.
  final bool permanent;
}

class UploadException extends AppException {
  const UploadException([
    super.message = 'We could not upload your image. Please try again.',
  ]);
}

class LocationUnavailableException extends AppException {
  const LocationUnavailableException([
    super.message = 'We could not get your location. You can still pick a location manually.',
  ]);
}

class AiUnavailableException extends AppException {
  const AiUnavailableException([
    super.message = 'Item identification is unavailable right now. You can search the waste guide instead.',
  ]);
}

class ServerException extends AppException {
  const ServerException([
    super.message = 'Something went wrong on our side. Please try again in a moment.',
  ]);
}
