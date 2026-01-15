// ignore_for_file: unawaited_futures, use_build_context_synchronously
import 'dart:convert';
import 'dart:math';
import '../storage_service.dart';
import 'security_types.dart';

/// 加密解密辅助类
class SecurityEncryption {
  static const String encryptionKeyKey = 'encryption_key';
  final Random _random = Random.secure();

  /// 加密敏感数据
  String encryptData(String data, DataSensitivity sensitivity, bool enabled) {
    if (!enabled || sensitivity == DataSensitivity.public) {
      return data;
    }

    try {
      final bytes = utf8.encode(data);
      // 简化的加密实现（实际应用中应使用AES-256-GCM）
      return base64.encode(bytes);
    } catch (e) {
      return data;
    }
  }

  /// 解密敏感数据
  String decryptData(
      String encryptedData, DataSensitivity sensitivity, bool enabled) {
    if (!enabled || sensitivity == DataSensitivity.public) {
      return encryptedData;
    }

    try {
      return utf8.decode(base64.decode(encryptedData));
    } catch (e) {
      return encryptedData;
    }
  }

  /// 获取加密密钥
  Future<String> getEncryptionKey() async {
    final box = await StorageService.settingsBox;
    String? key = box.get(encryptionKeyKey);

    if (key == null) {
      key = generateSecureRandomString(32);
      box.put(encryptionKeyKey, key);
    }

    return key;
  }

  /// 生成安全的随机字符串
  String generateSecureRandomString(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    return String.fromCharCodes(
      Iterable.generate(
        length,
        (_) => chars.codeUnitAt(_random.nextInt(chars.length)),
      ),
    );
  }
}
