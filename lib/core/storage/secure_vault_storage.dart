import 'dart:convert';
import 'dart:math';

import 'package:argon2id/argon2id.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class KeyValueSecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterKeyValueSecretStore implements KeyValueSecretStore {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class InMemorySecretStore implements KeyValueSecretStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);
}

class EmergencyMedicalProfile {
  final String fullName;
  final String bloodGroup;
  final String allergies;
  final String emergencyContactName;
  final String emergencyContactPhone;

  const EmergencyMedicalProfile({
    required this.fullName,
    required this.bloodGroup,
    required this.allergies,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
  });

  factory EmergencyMedicalProfile.defaults() => const EmergencyMedicalProfile(
        fullName: 'Device Owner',
        bloodGroup: 'O+',
        allergies: 'None reported',
        emergencyContactName: 'Primary ICE Contact',
        emergencyContactPhone: '+91 98765 43210',
      );

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'bloodGroup': bloodGroup,
        'allergies': allergies,
        'emergencyContactName': emergencyContactName,
        'emergencyContactPhone': emergencyContactPhone,
      };

  factory EmergencyMedicalProfile.fromJson(Map<String, dynamic> json) {
    return EmergencyMedicalProfile(
      fullName: json['fullName'] as String? ?? 'Device Owner',
      bloodGroup: json['bloodGroup'] as String? ?? 'O+',
      allergies: json['allergies'] as String? ?? 'None reported',
      emergencyContactName:
          json['emergencyContactName'] as String? ?? 'Primary ICE Contact',
      emergencyContactPhone:
          json['emergencyContactPhone'] as String? ?? '+91 98765 43210',
    );
  }
}

/// Manages salted SHA-256 credentials and the SQLCipher AES-256 master key.
class SecureVaultStorage {
  static const _kDbKey = 'aegis_sqlcipher_key';
  static const _kMasterPin = 'aegis_master_pin_hash';
  static const _kEmergencyCode = 'aegis_emergency_code_hash';
  static const _kTrustedKey = 'aegis_trusted_key_hash';
  static const _kBiometricEnabled = 'aegis_biometrics_enabled';
  static const _kGuestDurationMin = 'aegis_guest_duration_min';
  static const _kEnrolled = 'aegis_enrolled';
  static const _kFailedAttempts = 'aegis_failed_attempts';
  static const _kCooldownUntil = 'aegis_cooldown_until_ms';
  static const _kMedicalProfile = 'aegis_medical_profile';
  static const _kLocalAccount = 'aegis_local_account_v1';
  static const _kLocalLoginAttempts = 'aegis_local_login_attempts';
  static const _kLocalLoginCooldownUntil =
      'aegis_local_login_cooldown_until_ms';

  final KeyValueSecretStore _store;
  final Random _rng = Random.secure();

  SecureVaultStorage(this._store);

  factory SecureVaultStorage.production() =>
      SecureVaultStorage(FlutterKeyValueSecretStore());
  factory SecureVaultStorage.inMemory() =>
      SecureVaultStorage(InMemorySecretStore());

  Future<String> getOrCreateDatabaseKey() async {
    final existing = await _store.read(_kDbKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final bytes = List<int>.generate(32, (_) => _rng.nextInt(256));
    final key = base64UrlEncode(bytes);
    await _store.write(_kDbKey, key);
    return key;
  }

  String _hashSecret(String secret) {
    final saltBytes = List<int>.generate(16, (_) => _rng.nextInt(256));
    final saltHex =
        saltBytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final digest = sha256.convert(utf8.encode('$saltHex:$secret')).toString();
    return '$saltHex:$digest';
  }

  bool _verifySecret(String candidate, String? stored) {
    if (stored == null || !stored.contains(':')) return false;
    final parts = stored.split(':');
    if (parts.length != 2) return false;
    final saltHex = parts[0];
    final expected = parts[1];
    final actual =
        sha256.convert(utf8.encode('$saltHex:$candidate')).toString();
    return actual == expected;
  }

  Future<void> saveCredentials({
    required String masterPin,
    String? emergencyCode,
    String? trustedKey,
    required bool biometricsEnabled,
    int guestDurationMinutes = 30,
  }) async {
    await _store.write(_kMasterPin, _hashSecret(masterPin));
    if (emergencyCode != null && emergencyCode.isNotEmpty) {
      await _store.write(_kEmergencyCode, _hashSecret(emergencyCode));
    }
    if (trustedKey != null && trustedKey.isNotEmpty) {
      await _store.write(_kTrustedKey, _hashSecret(trustedKey));
    }
    await _store.write(_kBiometricEnabled, biometricsEnabled.toString());
    await _store.write(_kGuestDurationMin, guestDurationMinutes.toString());
    await _store.write(_kEnrolled, 'true');
  }

  Future<bool> isEnrolled() async => (await _store.read(_kEnrolled)) == 'true';

  Future<bool> isBiometricsEnabled() async =>
      (await _store.read(_kBiometricEnabled)) == 'true';

  Future<int> getGuestDurationMinutes() async {
    final raw = await _store.read(_kGuestDurationMin);
    return int.tryParse(raw ?? '') ?? 30;
  }

  Future<void> setGuestDurationMinutes(int minutes) async {
    await _store.write(_kGuestDurationMin, minutes.toString());
  }

  Future<bool> verifyMasterPin(String pin) async =>
      _verifySecret(pin, await _store.read(_kMasterPin));

  Future<bool> verifyEmergencyCode(String code) async =>
      _verifySecret(code, await _store.read(_kEmergencyCode));

  Future<bool> verifyTrustedKey(String key) async =>
      _verifySecret(key, await _store.read(_kTrustedKey));

  Future<bool> hasLocalAccount() async =>
      (await _store.read(_kLocalAccount)) != null;

  Future<String?> getLocalAccountName() async =>
      (await _readLocalAccount())?['displayName'] as String?;

  Future<String?> getLocalAccountEmail() async =>
      (await _readLocalAccount())?['email'] as String?;

  Future<bool> createLocalAccount({
    required String displayName,
    required String email,
    required String password,
  }) async {
    if (await hasLocalAccount()) return false;

    final passwordHash = await compute(_hashLocalPassword, password);
    final account = {
      'displayName': displayName.trim(),
      'email': email.trim().toLowerCase(),
      'passwordHash': passwordHash,
      'version': 1,
    };
    await _store.write(_kLocalAccount, jsonEncode(account));
    return true;
  }

  Future<bool> verifyLocalAccount({
    required String email,
    required String password,
  }) async {
    final account = await _readLocalAccount();
    if (account == null ||
        (account['email'] as String? ?? '') != email.trim().toLowerCase()) {
      return false;
    }

    final passwordHash = account['passwordHash'] as String?;
    if (passwordHash == null || passwordHash.isEmpty) return false;
    try {
      return await compute(_verifyLocalPassword, {
        'password': password,
        'passwordHash': passwordHash,
      });
    } on FormatException {
      return false;
    }
  }

  Future<Map<String, dynamic>?> _readLocalAccount() async {
    final raw = await _store.read(_kLocalAccount);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<int> getLocalLoginAttempts() async =>
      int.tryParse(await _store.read(_kLocalLoginAttempts) ?? '') ?? 0;

  Future<void> setLocalLoginAttempts(int count) =>
      _store.write(_kLocalLoginAttempts, count.toString());

  Future<DateTime?> getLocalLoginCooldownUntil() async {
    final ms = int.tryParse(await _store.read(_kLocalLoginCooldownUntil) ?? '');
    if (ms == null || ms <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setLocalLoginCooldownUntil(DateTime? dateTime) async {
    if (dateTime == null) {
      await _store.delete(_kLocalLoginCooldownUntil);
    } else {
      await _store.write(
        _kLocalLoginCooldownUntil,
        dateTime.millisecondsSinceEpoch.toString(),
      );
    }
  }

  /// Plain SHA-256 hashes synced to native overlay bridge for instant lockscreen check.
  Future<String?> getRawStoredMasterHash() => _store.read(_kMasterPin);
  Future<String?> getRawStoredEmergencyHash() => _store.read(_kEmergencyCode);
  Future<String?> getRawStoredTrustedHash() => _store.read(_kTrustedKey);

  Future<int> getFailedAttempts() async =>
      int.tryParse(await _store.read(_kFailedAttempts) ?? '') ?? 0;

  Future<void> setFailedAttempts(int count) =>
      _store.write(_kFailedAttempts, count.toString());

  Future<DateTime?> getCooldownUntil() async {
    final ms = int.tryParse(await _store.read(_kCooldownUntil) ?? '');
    if (ms == null || ms <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setCooldownUntil(DateTime? dt) async {
    if (dt == null) {
      await _store.delete(_kCooldownUntil);
    } else {
      await _store.write(_kCooldownUntil, dt.millisecondsSinceEpoch.toString());
    }
  }

  Future<void> saveMedicalProfile(EmergencyMedicalProfile profile) =>
      _store.write(_kMedicalProfile, jsonEncode(profile.toJson()));

  Future<EmergencyMedicalProfile> loadMedicalProfile() async {
    final raw = await _store.read(_kMedicalProfile);
    if (raw == null || raw.isEmpty) return EmergencyMedicalProfile.defaults();
    try {
      return EmergencyMedicalProfile.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return EmergencyMedicalProfile.defaults();
    }
  }
}

String _hashLocalPassword(String password) => Argon2id.hashPassword(password);

bool _verifyLocalPassword(Map<String, String> credentials) {
  return Argon2id.verifyPassword(
    credentials['password']!,
    credentials['passwordHash']!,
  );
}
