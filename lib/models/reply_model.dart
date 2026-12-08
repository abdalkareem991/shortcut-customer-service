import 'dart:convert';

class ReplyModel {
  const ReplyModel({
    this.id,
    required this.title,
    required this.content,
    required this.category,
    this.keywords = const [],
    this.isFavorite = false,
    this.usageCount = 0,
  });

  final int? id;
  final String title;
  final String content;
  final String category;
  final List<String> keywords;
  final bool isFavorite;
  final int usageCount;

  ReplyModel copyWith({
    int? id,
    String? title,
    String? content,
    String? category,
    List<String>? keywords,
    bool? isFavorite,
    int? usageCount,
  }) => ReplyModel(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    category: category ?? this.category,
    keywords: keywords ?? this.keywords,
    isFavorite: isFavorite ?? this.isFavorite,
    usageCount: usageCount ?? this.usageCount,
  );

  Map<String, Object?> toMap({bool includeId = true}) => {
    if (includeId && id != null) 'id': id,
    'title': title,
    'content': content,
    'category': category,
    'keywords': jsonEncode(keywords),
    'isFavorite': isFavorite ? 1 : 0,
    'usageCount': usageCount,
  };

  factory ReplyModel.fromMap(Map<String, Object?> map) {
    final rawKeywords = map['keywords'];
    List<String> keywords;
    if (rawKeywords is List) {
      keywords = rawKeywords.map((e) => e.toString()).toList();
    } else if (rawKeywords is String && rawKeywords.isNotEmpty) {
      try {
        keywords =
            (jsonDecode(rawKeywords) as List).map((e) => e.toString()).toList();
      } on FormatException {
        keywords =
            rawKeywords
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();
      }
    } else {
      keywords = [];
    }

    return ReplyModel(
      id: (map['id'] as num?)?.toInt(),
      title: (map['title'] ?? '').toString(),
      content: (map['content'] ?? '').toString(),
      category: (map['category'] ?? 'الاستفسارات').toString(),
      keywords: keywords,
      isFavorite: map['isFavorite'] == true || map['isFavorite'] == 1,
      usageCount: (map['usageCount'] as num?)?.toInt() ?? 0,
    );
  }
}
