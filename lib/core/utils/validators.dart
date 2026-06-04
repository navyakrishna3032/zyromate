class Validators {
  Validators._();

  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? mobileNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Mobile number is required';
    final cleaned = value.replaceAll(RegExp(r'\s'), '');
    if (cleaned.length < 10) return 'Enter a valid mobile number';
    if (!RegExp(r'^[0-9+]{10,15}$').hasMatch(cleaned)) {
      return 'Enter a valid mobile number';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.trim().isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w.-]+@[\w.-]+\.\w{2,}$').hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? date(String? value) {
    if (value == null || value.trim().isEmpty) return 'Date is required';
    return null;
  }
}
