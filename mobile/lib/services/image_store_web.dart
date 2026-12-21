import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../l10n/l10n.dart';
import 'image_export_error.dart';

export 'image_export_error.dart';

/// Bản dành cho web: giữ ảnh trong bộ nhớ, mất khi tải lại trang.
class ImageStore {
  ImageStore._();

  static final Map<String, Uint8List> _memory = {};

  static Future<void> init() async {}

  static Future<String> save(String name, Uint8List bytes) async {
    _memory[name] = bytes;
    return name;
  }

  /// Trên web: tải ảnh về thư mục Tải xuống của trình duyệt.
  static Future<void> exportToDevice(
    String key, {
    required String fileName,
  }) async {
    final bytes = _memory[key];
    if (bytes == null) {
      throw ImageExportException(
        AppLang.t(
          'Ảnh không còn trong phiên này.',
          'This photo is no longer available in this session.',
        ),
      );
    }
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'image/jpeg'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName;
    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
  }

  static const exportAlbum = 'Clever Skincare';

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
