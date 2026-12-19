import 'package:flutter/foundation.dart';

import '../models/analysis_history.dart';
import 'history_store.dart';
import 'image_store.dart';

/// Nguồn dữ liệu lịch sử duy nhất cho mọi màn hình. Các màn hình lắng nghe
/// đối tượng này nên số liệu luôn cập nhật ngay sau mỗi lần phân tích.
class HistoryRepository extends ChangeNotifier {
  HistoryRepository(this._store);

  final HistoryStore _store;

  /// Gọi sau khi thêm một lần phân tích (dùng để đồng bộ tài khoản).
  void Function(AnalysisHistory added)? onAdded;

  /// Gọi sau khi người dùng xoá các lần phân tích (dùng để đồng bộ tài khoản).
  void Function(List<AnalysisHistory> removed)? onRemoved;

  List<AnalysisHistory> _items = const [];
  bool _loaded = false;
  Object? _loadError;

  /// Mới nhất trước.
  List<AnalysisHistory> get items => _items;
  bool get isLoaded => _loaded;
  Object? get loadError => _loadError;

  AnalysisHistory? get latest => _items.isEmpty ? null : _items.first;
  AnalysisHistory? get previous => _items.length > 1 ? _items[1] : null;

  int get total => _items.length;

  int? get averageScore {
    if (_items.isEmpty) return null;
    final sum = _items.fold<int>(0, (acc, h) => acc + h.score);
    return (sum / _items.length).round();
  }

  /// Chênh lệch điểm giữa lần gần nhất và lần trước đó.
  int? get improvement {
    final a = latest, b = previous;
    if (a == null || b == null) return null;
    return a.score - b.score;
  }

  /// Số ngày kể từ lần phân tích đầu tiên (tính cả ngày đầu).
  int get daysUsed {
    if (_items.isEmpty) return 0;
    return DateTime.now().difference(_items.last.createdAt).inDays + 1;
  }

  Future<void> load() async {
    try {
      _items = await _store.getAll();
      _loadError = null;
    } catch (e) {
      _loadError = e;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<AnalysisHistory> add(AnalysisHistory history) async {
    final id = await _store.insert(history);
    final saved = history.copyWith(id: id);
    _items = [saved, ..._items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    onAdded?.call(saved);
    return saved;
  }

  Future<void> remove(AnalysisHistory history) async {
    await _removeLocal(history);
    notifyListeners();
    onRemoved?.call([history]);
  }

  Future<void> _removeLocal(AnalysisHistory history) async {
    final id = history.id;
    if (id != null) await _store.delete(id);
    await ImageStore.delete(history.imagePath);
    await ImageStore.delete(history.annotatedPath);
    _items = _items
        .where((h) => !identical(h, history) && h.uid != history.uid)
        .toList();
  }

  Future<void> clear() async {
    final removed = _items;
    await _store.clear();
    await ImageStore.clearAll();
    _items = const [];
    notifyListeners();
    if (removed.isNotEmpty) onRemoved?.call(removed);
  }

  /// Áp dữ liệu tải về từ tài khoản: thêm các lần phân tích từ máy khác và xoá
  /// các lần đã bị xoá ở máy khác. Không gọi [onAdded]/[onRemoved].
  Future<void> applyRemote({
    required List<AnalysisHistory> items,
    required Set<String> deletedUids,
  }) async {
    var changed = false;
    for (final h in _items.where((h) => deletedUids.contains(h.uid)).toList()) {
      await _removeLocal(h);
      changed = true;
    }
    final known = _items.map((h) => h.uid).toSet();
    final added = <AnalysisHistory>[];
    for (final h in items) {
      if (known.contains(h.uid) || deletedUids.contains(h.uid)) continue;
      final id = await _store.insert(h);
      added.add(h.copyWith(id: id));
      known.add(h.uid);
    }
    if (added.isNotEmpty) {
      _items = [..._items, ...added]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      changed = true;
    }
    if (changed) notifyListeners();
  }
}
