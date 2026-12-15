import 'package:flutter/foundation.dart';

import '../models/analysis_history.dart';
import 'history_store.dart';
import 'image_store.dart';

/// Nguồn dữ liệu lịch sử duy nhất cho mọi màn hình. Các màn hình lắng nghe
/// đối tượng này nên số liệu luôn cập nhật ngay sau mỗi lần phân tích.
class HistoryRepository extends ChangeNotifier {
  HistoryRepository(this._store);

  final HistoryStore _store;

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
    return saved;
  }

  Future<void> remove(AnalysisHistory history) async {
    final id = history.id;
    if (id != null) await _store.delete(id);
    await ImageStore.delete(history.imagePath);
    await ImageStore.delete(history.annotatedPath);
    _items = _items.where((h) => !identical(h, history) && h.id != id).toList();
    notifyListeners();
  }

  Future<void> clear() async {
    await _store.clear();
    await ImageStore.clearAll();
    _items = const [];
    notifyListeners();
  }
}
