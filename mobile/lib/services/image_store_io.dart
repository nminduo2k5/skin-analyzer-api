import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'image_export_error.dart';

export 'image_export_error.dart';

class ImageStore {
  ImageStore._();

  static String? _dir;

  static Future<void> init() async {
    if (_dir != null) return;
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, 'analyses'));
      await dir.create(recursive: true);
      _dir = dir.path;
    } catch (_) {
      // Không có plugin (ví dụ trong unit test): kho ảnh coi như trống.
    }
  }

  /// Chỉ lưu tên tệp chứ không lưu đường dẫn tuyệt đối, vì trên iOS đường dẫn
  /// thư mục ứng dụng thay đổi sau mỗi lần cập nhật.
  static String? _resolve(String key) {
    if (key.isEmpty) return null;
    if (p.isAbsolute(key)) return key; // dữ liệu cũ từ phiên bản 1
    final dir = _dir;
    return dir == null ? null : p.join(dir, key);
  }

  static Future<String> save(String name, Uint8List bytes) async {
    await init();
    final dir = _dir;
    if (dir == null) throw StateError('Kho ảnh chưa sẵn sàng');
    await File(p.join(dir, name)).writeAsBytes(bytes, flush: true);
    return name;
  }

  /// Lưu một bản sao của ảnh vào thư viện ảnh của máy (album "Clever Skincare").
  ///
  /// [fileName] chỉ dùng trên web; trên điện thoại tên tệp do hệ thống đặt.
  static Future<void> exportToDevice(
    String key, {
    required String fileName,
  }) async {
    final path = _resolve(key);
    if (path == null || !await File(path).exists()) {
      throw const ImageExportException('Ảnh không còn trên thiết bị.');
    }
    try {
      if (!await Gal.hasAccess(toAlbum: true) &&
          !await Gal.requestAccess(toAlbum: true)) {
        throw const ImageExportException(
          'Ứng dụng chưa được cấp quyền lưu ảnh. Hãy bật quyền Ảnh trong Cài đặt.',
        );
      }
      await Gal.putImage(path, album: exportAlbum);
    } on GalException catch (e) {
      throw ImageExportException(switch (e.type) {
        GalExceptionType.accessDenied =>
          'Ứng dụng chưa được cấp quyền lưu ảnh. Hãy bật quyền Ảnh trong Cài đặt.',
        GalExceptionType.notEnoughSpace =>
          'Bộ nhớ máy đã đầy, không lưu được ảnh.',
        _ => 'Không lưu được ảnh. Vui lòng thử lại.',
      });
    } on ImageExportException {
      rethrow;
    } catch (_) {
      throw const ImageExportException('Không lưu được ảnh. Vui lòng thử lại.');
    }
  }

  static const exportAlbum = 'Clever Skincare';

  static Future<void> delete(String key) async {
    // Không xoá tệp nằm ngoài kho ảnh của ứng dụng.
    if (key.isEmpty || p.isAbsolute(key)) return;
    final path = _resolve(key);
    if (path == null) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  static Future<void> clearAll() async {
    final dir = _dir;
    if (dir == null) return;
    try {
      final d = Directory(dir);
      if (await d.exists()) {
        await for (final entity in d.list()) {
          if (entity is File) await entity.delete();
        }
      }
    } catch (_) {}
  }

  static Widget image(
    String key, {
    required Widget fallback,
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
    int? cacheWidth,
  }) {
    final path = _resolve(key);
    if (path == null) return fallback;
    return Image.file(
      File(path),
      fit: fit,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
