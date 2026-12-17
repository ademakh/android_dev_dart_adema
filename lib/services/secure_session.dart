import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'local_storage.dart';

class SecureSession {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _sessionKey = 'foodgo_demo_session';
  static const _accountsKey = 'foodgo_accounts_v1';

  static const guestName = 'Guest name';
  static const demoName = 'Adema';
  static const demoEmail = 'student@narxoz.kz';
  static const demoPassword = '123456';

  static final email = ValueNotifier<String?>(null);

  static bool get isLoggedIn => email.value != null;

  static final _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 210000,
    bits: 256,
  );

  // Загрузка сохранённых аккаунтов
  static Future<Map<String, dynamic>> _loadAccounts() async {
    final raw = await _storage.read(key: _accountsKey);

    if (raw == null) {
      return <String, dynamic>{};
    }

    return jsonDecode(raw) as Map<String, dynamic>;
  }

  // Создание защищённого хеша пароля
  static Future<String> _hashPassword(String password, List<int> salt) async {
    final key = await _algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    return base64Encode(await key.extractBytes());
  }

  static Future<void> _updateUser(String? userEmail, String name) async {
    try {
      await LocalStorage.saveUserName(name);
    } catch (error) {
      debugPrint('Name storage error: $error');
    }

    email.value = userEmail;
  }

  // Загрузка сессии при запуске
  static Future<void> init() async {
    try {
      final savedEmail = await _storage
          .read(key: _sessionKey)
          .timeout(const Duration(seconds: 4));

      if (savedEmail == null) {
        await _updateUser(null, guestName);
        return;
      }

      if (savedEmail == demoEmail) {
        await _updateUser(demoEmail, demoName);
        return;
      }

      final accounts = await _loadAccounts().timeout(
        const Duration(seconds: 4),
      );

      final account = accounts[savedEmail];

      if (account is Map<String, dynamic>) {
        await _updateUser(savedEmail, account['name'] as String);
      } else {
        await _updateUser(null, guestName);
      }
    } catch (error) {
      debugPrint('Secure session error: $error');
      await _updateUser(null, guestName);
    }
  }

  static Future<void> _activate(String userEmail, String name) async {
    await _storage.write(key: _sessionKey, value: userEmail);

    await _updateUser(userEmail, name);
  }

  // Регистрация нового пользователя
  static Future<void> register({
    required String name,
    required String userEmail,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = userEmail.trim().toLowerCase();

    if (cleanName.isEmpty) {
      throw StateError('Введите имя');
    }

    final validEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!validEmail.hasMatch(cleanEmail)) {
      throw StateError('Некорректный email');
    }

    if (password.length < 6) {
      throw StateError('Пароль должен содержать минимум 6 символов');
    }

    final accounts = await _loadAccounts();

    if (accounts.containsKey(cleanEmail) || cleanEmail == demoEmail) {
      throw StateError('Пользователь с таким email уже существует');
    }

    final random = Random.secure();

    final salt = List<int>.generate(16, (_) => random.nextInt(256));

    final passwordHash = await _hashPassword(password, salt);

    accounts[cleanEmail] = {
      'name': cleanName,
      'email': cleanEmail,
      'salt': base64Encode(salt),
      'passwordHash': passwordHash,
    };

    await _storage.write(key: _accountsKey, value: jsonEncode(accounts));

    // Автоматический вход после регистрации
    await _activate(cleanEmail, cleanName);
  }

  // Вход в существующий аккаунт
  static Future<bool> authenticate(String userEmail, String password) async {
    final cleanEmail = userEmail.trim().toLowerCase();

    // Старый учебный аккаунт
    if (cleanEmail == demoEmail && password == demoPassword) {
      await _activate(demoEmail, demoName);
      return true;
    }

    final accounts = await _loadAccounts();

    final account = accounts[cleanEmail];

    if (account is! Map<String, dynamic>) {
      return false;
    }

    final salt = base64Decode(account['salt'] as String);

    final passwordHash = await _hashPassword(password, salt);

    if (passwordHash != account['passwordHash']) {
      return false;
    }

    await _activate(cleanEmail, account['name'] as String);

    return true;
  }

  // Выход из аккаунта
  static Future<void> signOut() async {
    await _storage.delete(key: _sessionKey);

    await _updateUser(null, guestName);
  }
}
