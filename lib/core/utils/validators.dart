/// Form validators. Each message explains how to recover.
class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static String? required(String? v, {String field = 'This field'}) {
    if (v == null || v.trim().isEmpty) return '$field is required.';
    return null;
  }

  static String? fullName(String? v) {
    final r = required(v, field: 'Your name');
    if (r != null) return r;
    if (v!.trim().length < 2) return 'Please enter at least 2 characters.';
    return null;
  }

  static String? email(String? v) {
    final r = required(v, field: 'Email');
    if (r != null) return r;
    if (!_email.hasMatch(v!.trim())) return 'Enter a valid email, e.g. name@example.com.';
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required.';
    if (v.length < 8) return 'Use at least 8 characters.';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }

  /// Login only checks presence, so older/shorter passwords are not rejected client-side.
  static String? loginPassword(String? v) =>
      (v == null || v.isEmpty) ? 'Enter your password.' : null;

  static String? Function(String?) confirmPassword(String Function() original) => (v) {
        if (v == null || v.isEmpty) return 'Please confirm your password.';
        if (v != original()) return 'Passwords do not match. Please retype them.';
        return null;
      };

  static String? Function(String?) minLength(int n, {String field = 'This field'}) => (v) {
        final r = required(v, field: field);
        if (r != null) return r;
        if (v!.trim().length < n) return '$field needs at least $n characters.';
        return null;
      };
}
