class Validators {
  static String? validateEmail(String? email) {
    if (email == null || email.trim().isEmpty) {
      return 'Email tidak boleh kosong';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(email.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    if (password.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  static String? validateConfirmPassword(String? password, String? confirm) {
    if (confirm == null || confirm.isEmpty) {
      return 'Konfirmasi password tidak boleh kosong';
    }
    if (password != confirm) {
      return 'Konfirmasi password tidak cocok';
    }
    return null;
  }

  static String? validateName(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'Nama tidak boleh kosong';
    }
    if (name.trim().length < 3) {
      return 'Nama minimal 3 karakter';
    }
    return null;
  }

  static String? validateUsername(String? username) {
    if (username == null || username.trim().isEmpty) {
      return 'Username tidak boleh kosong';
    }
    final usernameRegex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!usernameRegex.hasMatch(username.trim())) {
      return 'Username hanya boleh huruf, angka, dan underscore';
    }
    if (username.trim().length < 3) {
      return 'Username minimal 3 karakter';
    }
    return null;
  }

  static String? validatePhone(String? phone) {
    if (phone == null || phone.trim().isEmpty) {
      return 'Nomor telepon tidak boleh kosong';
    }
    final cleaned = phone.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (!cleaned.startsWith('0') && !cleaned.startsWith('62')) {
      return 'Nomor telepon harus dimulai dengan 0 atau 62';
    }
    if (cleaned.length < 10) {
      return 'Nomor telepon minimal 10 digit';
    }
    if (!RegExp(r'^\d+$').hasMatch(cleaned)) {
      return 'Nomor telepon hanya boleh mengandung angka';
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    return null;
  }
}
