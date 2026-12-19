import 'dart:convert';
import 'dart:math';

/// Một loại vấn đề da được phát hiện và số vùng tương ứng.
class Detection {
  final int classId;
  final String name;
  final int count;

  const Detection({
    required this.classId,
    required this.name,
    required this.count,
  });

  /// Trả về null nếu dữ liệu từ máy chủ không đúng định dạng.
  static Detection? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final classId = raw['class_id'];
    final count = raw['count'];
    final name = raw['name'];
    if (classId is! num || count is! num) return null;
    return Detection(
      classId: classId.toInt(),
      name: name is String ? name : '',
      count: count.toInt(),
    );
  }

  static List<Detection> parseList(Object? raw) {
    if (raw is! List) return const [];
    return raw.map(tryParse).whereType<Detection>().toList();
  }

  Map<String, dynamic> toJson() => {
    'class_id': classId,
    'name': name,
    'count': count,
  };
}

/// Sinh mã ngẫu nhiên 32 ký tự hex để nhận diện một lần phân tích trên mọi máy.
String newHistoryUid() {
  final rnd = Random.secure();
  return List.generate(
    16,
    (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

class AnalysisHistory {
  /// Khoá trong SQLite trên máy này.
  final int? id;

  /// Mã đồng bộ, giống nhau trên mọi máy của cùng tài khoản.
  final String uid;

  /// Khoá ảnh gốc trong kho ảnh của ứng dụng (xem ImageStore).
  final String imagePath;

  /// Khoá ảnh đã đánh dấu vùng phát hiện. Rỗng nếu không có.
  final String annotatedPath;
  final int score;
  final int totalIssues;
  final List<Detection> detections;
  final DateTime createdAt;

  AnalysisHistory({
    this.id,
    String? uid,
    required this.imagePath,
    required this.annotatedPath,
    required this.score,
    required this.totalIssues,
    required this.detections,
    required this.createdAt,
  }) : uid = (uid == null || uid.isEmpty) ? newHistoryUid() : uid;

  /// Ảnh chỉ nằm trên máy đã chụp; mục tải về từ tài khoản không có ảnh.
  bool get hasImage => imagePath.isNotEmpty;

  AnalysisHistory copyWith({int? id}) => AnalysisHistory(
    id: id ?? this.id,
    uid: uid,
    imagePath: imagePath,
    annotatedPath: annotatedPath,
    score: score,
    totalIssues: totalIssues,
    detections: detections,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uid': uid,
      'imagePath': imagePath,
      'annotatedPath': annotatedPath,
      // Cột cũ (v1) từng chứa ảnh base64; giữ lại để tương thích lược đồ.
      'annotatedImage': '',
      'score': score,
      'totalIssues': totalIssues,
      'results': jsonEncode(detections.map((d) => d.toJson()).toList()),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AnalysisHistory.fromMap(Map<String, dynamic> map) {
    Object? decoded;
    try {
      decoded = jsonDecode(map['results'] as String? ?? '[]');
    } on FormatException {
      decoded = null;
    }
    return AnalysisHistory(
      id: map['id'] as int?,
      uid: map['uid'] as String?,
      imagePath: map['imagePath'] as String? ?? '',
      annotatedPath: map['annotatedPath'] as String? ?? '',
      score: (map['score'] as num?)?.toInt() ?? 0,
      totalIssues: (map['totalIssues'] as num?)?.toInt() ?? 0,
      detections: Detection.parseList(decoded),
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  /// Dữ liệu gửi lên tài khoản: chỉ kết quả, không bao giờ có ảnh.
  Map<String, dynamic> toSyncJson() => {
    'id': uid,
    'score': score,
    'total_issues': totalIssues,
    'created_at': createdAt.toUtc().toIso8601String(),
    'results': detections.map((d) => d.toJson()).toList(),
  };

  /// Đọc một mục từ máy chủ. Trả về null nếu dữ liệu không hợp lệ.
  static AnalysisHistory? tryParseSync(Object? raw) {
    if (raw is! Map) return null;
    final uid = raw['id'];
    final score = raw['score'];
    final total = raw['total_issues'];
    final created = DateTime.tryParse(raw['created_at'] as String? ?? '');
    if (uid is! String || uid.isEmpty || score is! num || created == null) {
      return null;
    }
    final detections = Detection.parseList(raw['results']);
    return AnalysisHistory(
      uid: uid,
      imagePath: '',
      annotatedPath: '',
      score: score.toInt().clamp(0, 100),
      totalIssues: total is num
          ? total.toInt()
          : detections.fold<int>(0, (a, d) => a + d.count),
      detections: detections,
      createdAt: created.toLocal(),
    );
  }
}
