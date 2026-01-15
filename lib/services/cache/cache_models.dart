// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads

/// L1 内存缓存条目
class CacheEntry<T> {
  final T value;
  final DateTime? expiresAt;
  final int size;

  CacheEntry({
    required this.value,
    this.expiresAt,
    required this.size,
  });

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
}

/// L2 磁盘缓存条目
class DiskCacheEntry {
  final dynamic value;
  final DateTime? expiresAt;

  DiskCacheEntry({
    required this.value,
    this.expiresAt,
  });

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  /// 序列化为Map（Hive存储）
  Map<String, dynamic> toMap() {
    return {
      'value': value,
      'expiresAt': expiresAt?.millisecondsSinceEpoch,
    };
  }

  /// 从Map反序列化
  factory DiskCacheEntry.fromMap(Map<String, dynamic> map) {
    return DiskCacheEntry(
      value: map['value'],
      expiresAt: map['expiresAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['expiresAt'] as int)
          : null,
    );
  }
}
