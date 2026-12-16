import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureSession {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  static const String _key = 'foodgo_demo_session';

  static final email = ValueNotifier<String?>(null);

  static Future<void> init() async {
    try {
      email.value = await _storage
          .read(key: _key)
          .timeout(const Duration(seconds: 4));
    } catch (error) {
      debugPrint('Secure Storage error: $error');
    }
  }

  static Future<void> signIn(String userEmail) async {
    await _storage.write(
      key: _key,
      value: userEmail,
    );

    email.value = userEmail;
  }

  static Future<void> signOut() async {
    await _storage.delete(key: _key);

    email.value = null;
  }
}