/// User-friendly exception wrapper for WORKBRIDGE.
///
/// Maps raw Firebase/platform exceptions to messages safe to show in the UI.
/// Technical details are preserved in [code] for logging/debugging.
class AppException implements Exception {
  const AppException(this.message, {this.code});

  /// Human-readable message suitable for display in UI.
  final String message;

  /// Raw error code for debugging (e.g., 'permission-denied').
  final String? code;

  @override
  String toString() => 'AppException($code): $message';

  /// Maps FirebaseAuthException codes to user-friendly messages.
  static AppException fromAuthCode(String code, {String? fallbackMessage}) {
    return switch (code) {
      'user-not-found'         => const AppException('No account exists with this email address. Please sign up.', code: 'user-not-found'),
      'wrong-password'         => const AppException('Incorrect email or password. Please verify and try again.', code: 'wrong-password'),
      'invalid-credential'     => const AppException('Incorrect email or password. Please verify and try again.', code: 'invalid-credential'),
      'email-already-in-use'   => const AppException('This email address is already registered. Please log in.', code: 'email-already-in-use'),
      'weak-password'          => const AppException('The password entered is too weak. Choose at least 8 characters.', code: 'weak-password'),
      'invalid-email'          => const AppException('The provided email address format is invalid.', code: 'invalid-email'),
      'user-disabled'          => const AppException('This user account has been disabled. Contact support.', code: 'user-disabled'),
      'too-many-requests'      => const AppException('Too many attempts. Please try again later.', code: 'too-many-requests'),
      'operation-not-allowed'  => const AppException('Email/password accounts are not enabled.', code: 'operation-not-allowed'),
      'network-request-failed' => const AppException('Network connection issue. Please check your internet connection.', code: 'network-request-failed'),
      _                        => AppException(fallbackMessage ?? 'Authentication failed. Please try again.', code: code),
    };
  }
}

/// Exception thrown when a user's account role is unrecognized, misspelled, or unauthorized.
/// WorkBridge strictly recognizes only three roles: Customer, Service_Provider, and Admin.
class AppRoleException extends AppException {
  /// The unrecognized role string retrieved from the database.
  final String? attemptedRole;

  const AppRoleException({
    required String message,
    this.attemptedRole,
    String? code = 'unrecognized-role',
  }) : super(message, code: code);

  @override
  String toString() => message;
}

