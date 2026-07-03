import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage = FlutterSecureStorage();

  // Write value to secure storage
  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  // Read value from secure storage
  Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }

  // Delete value from secure storage
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  // Read all values from secure storage
  Future<Map<String, String>> readAll() async {
    return await _storage.readAll();
  }
}
