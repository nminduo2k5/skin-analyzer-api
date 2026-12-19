import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:skin_app/data/product_catalog.dart';
import 'package:skin_app/models/skin_condition.dart';

void main() {
  test('mọi sản phẩm có ảnh tồn tại, tên không trùng', () {
    final names = <String>{};
    for (final p in productCatalog) {
      expect(File(p.image).existsSync(), isTrue, reason: p.image);
      expect(names.add('${p.brand} ${p.name}'), isTrue, reason: p.name);
      for (final id in p.forClassIds) {
        expect(SkinCondition.byId(id), isNotNull, reason: p.name);
      }
    }
  });

  test('vấn đề da nào cũng có ít nhất 2 sản phẩm gợi ý', () {
    for (final c in SkinCondition.all) {
      expect(productsFor(c.classId).length, 2, reason: c.name);
    }
  });

  test('ưu tiên sản phẩm có vấn đề da đứng đầu danh sách', () {
    // Nám (6): kem trị đốm nâu xếp trước kem chống nắng.
    final melasma = productsFor(6);
    expect(melasma.first.name, 'Anti-Pigment Day Cream SPF 30');
    for (final p in productsFor(5, limit: 99)) {
      expect(p.forClassIds, contains(5));
    }
  });
}
