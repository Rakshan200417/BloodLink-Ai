import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage();

  static const _keyAccessToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyUserId = 'user_id';
  static const _keyUserRole = 'user_role';
  static const _keyAccountStatus = 'account_status';
  static const _keyFullName = 'full_name';
  static const _keyEmail = 'email';
  static const _keyPhone = 'phone';

  Future<void> _write(String key, String value) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } else {
      try {
        await _storage.write(key: key, value: value);
      } catch (_) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(key, value);
      }
    }
  }

  Future<String?> _read(String key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } else {
      try {
        return await _storage.read(key: key);
      } catch (_) {
        final prefs = await SharedPreferences.getInstance();
        return prefs.getString(key);
      }
    }
  }

  Future<void> saveAuth({
    required String accessToken,
    required String refreshToken,
    required String userId,
    required String role,
    required String status,
    required String fullName,
    String? email,
    String? phone,
  }) async {
    await Future.wait([
      _write(_keyAccessToken, accessToken),
      _write(_keyRefreshToken, refreshToken),
      _write(_keyUserId, userId),
      _write(_keyUserRole, role),
      _write(_keyAccountStatus, status),
      _write(_keyFullName, fullName),
      if (email != null) _write(_keyEmail, email),
      if (phone != null) _write(_keyPhone, phone),
    ]);
  }

  Future<void> updateAccessToken(String newAccessToken) async {
    await _write(_keyAccessToken, newAccessToken);
  }

  Future<String?> getAccessToken() async => await _read(_keyAccessToken);
  Future<String?> getRefreshToken() async => await _read(_keyRefreshToken);
  Future<String?> getUserId() async => await _read(_keyUserId);
  Future<String?> getUserRole() async => await _read(_keyUserRole);
  Future<String?> getRole() async => await getUserRole();
  Future<String?> getAccountStatus() async => await _read(_keyAccountStatus);
  Future<String?> getFullName() async => await _read(_keyFullName);
  Future<String?> getEmail() async => await _read(_keyEmail);
  Future<String?> getPhone() async => await _read(_keyPhone);

  Future<bool> hasValidToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearAuth() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.remove(_keyAccessToken),
        prefs.remove(_keyRefreshToken),
        prefs.remove(_keyUserId),
        prefs.remove(_keyUserRole),
        prefs.remove(_keyAccountStatus),
        prefs.remove(_keyFullName),
        prefs.remove(_keyEmail),
        prefs.remove(_keyPhone),
      ]);
    } else {
      try {
        await _storage.deleteAll();
      } catch (_) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
      }
    }
  }

  Future<void> clearAll() async => await clearAuth();
}
