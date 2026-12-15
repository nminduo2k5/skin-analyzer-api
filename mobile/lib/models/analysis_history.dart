import 'dart:convert';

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

class AnalysisHistory {
  final int? id;

  /// Khoá ảnh gốc trong kho ảnh của ứng dụng (xem ImageStore).
  final String imagePath;

  /// Khoá ảnh đã đánh dấu vùng phát hiện. Rỗng nếu không có.
  final String annotatedPath;
  final int score;
  final int totalIssues;
  final List<Detection> detections;
  final DateTime createdAt;

  const AnalysisHistory({
    this.id,
    required this.imagePath,
    required this.annotatedPath,
    required this.score,
    required this.totalIssues,
    required this.detections,
    required this.createdAt,
  });

  AnalysisHistory copyWith({int? id}) => AnalysisHistory(
    id: id ?? this.id,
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
}
