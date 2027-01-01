import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _keyToken = 'jwt_token';
  static const _keyDriverId = 'driver_id';
  static const _keyDriverName = 'driver_name';

  static Future<void> saveAuth({
    required String token,
    required int driverId,
    required String driverName,
  }) async {
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyDriverId, value: driverId.toString());
    await _storage.write(key: _keyDriverName, value: driverName);
  }

  static Future<String?> getToken() => _storage.read(key: _keyToken);
  static Future<int?> getDriverId() async {
    final v = await _storage.read(key: _keyDriverId);
    return v == null ? null : int.tryParse(v);
  }
  static Future<String?> getDriverName() => _storage.read(key: _keyDriverName);

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> clear() => _storage.deleteAll();
}
