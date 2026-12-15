import 'dart:typed_data';

import 'package:flutter/widgets.dart';

/// Bản dành cho web: giữ ảnh trong bộ nhớ, mất khi tải lại trang.
class ImageStore {
  ImageStore._();

  static final Map<String, Uint8List> _memory = {};

  static Future<void> init() async {}

  static Future<String> save(String name, Uint8List bytes) async {
    _memory[name] = bytes;
    return name;
  }

  static Future<void> delete(String key) async {
    _memory.remove(key);
  }

  static Future<void> clearAll() async {
    _memory.clear();
  }

  static Widget image(
    String key, {
    required Widget fallback,
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
    int? cacheWidth,
  }) {
    final bytes = _memory[key];
    if (bytes == null) return fallback;
    return Image.memory(
      bytes,
      fit: fit,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
