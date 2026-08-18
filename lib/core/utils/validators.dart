class Validators {
  // Validasi Email
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return "Email must be filled";
    }
    if (!value.contains('@')) {
      return 'The email format must include "@"';
    }
    return null;
  }

  // Validasi Password
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password must be filled';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 character';
    }
    return null;
  }

  // Validasi username
  static String? username(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username must be filled';
    }
    if (value.length < 3) {
      return 'Username must be at least 3 character long';
    }
    return null;
  }
}
