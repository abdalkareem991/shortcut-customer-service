import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../l10n/app_strings.dart';
import '../models/reply_model.dart';
import '../services/database_service.dart';

class ReplyProvider extends ChangeNotifier {
  ReplyProvider(this._database);

  final DatabaseService _database;
  List<ReplyModel> _replies = [];
  String _searchQuery = '';
  String _selectedCategory = 'الكل';
  bool _isLoading = true;
  String? _error;

  static const categories = [
    'الكل',
    'المفضلة',
    'الترحيب',
    'الاستفسارات',
    'الشكاوى',
    'الدفع',
    'الإغلاق',
  ];

  List<ReplyModel> get replies => List.unmodifiable(_replies);
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<ReplyModel> get visibleReplies {
    final query = _searchQuery.trim().toLowerCase();
    const english = AppStrings(Locale('en'));
    final filtered =
        _replies.where((reply) {
          final categoryMatch =
              _selectedCategory == 'الكل' ||
              (_selectedCategory == 'المفضلة'
                  ? reply.isFavorite
                  : reply.category == _selectedCategory);
          final searchMatch =
              query.isEmpty ||
              reply.title.toLowerCase().contains(query) ||
              english
                  .replyTitleText(reply.title)
                  .toLowerCase()
                  .contains(query) ||
              reply.content.toLowerCase().contains(query) ||
              english
                  .replyContentText(reply.content)
                  .toLowerCase()
                  .contains(query) ||
              reply.category.toLowerCase().contains(query) ||
              _englishCategory(reply.category).contains(query) ||
              reply.keywords.any(
                (keyword) => keyword.toLowerCase().contains(query),
              );
          return categoryMatch && searchMatch;
        }).toList();
    filtered.sort((a, b) {
      final favoriteOrder = (b.isFavorite ? 1 : 0).compareTo(
        a.isFavorite ? 1 : 0,
      );
      if (favoriteOrder != 0) return favoriteOrder;
      final usageOrder = b.usageCount.compareTo(a.usageCount);
      return usageOrder != 0 ? usageOrder : b.id!.compareTo(a.id!);
    });
    return filtered;
  }

  String _englishCategory(String value) => switch (value) {
    'الكل' => 'all',
    'المفضلة' => 'favorites',
    'الترحيب' => 'welcome',
    'الاستفسارات' => 'inquiries',
    'الشكاوى' => 'complaints',
    'الدفع' => 'payments',
    'الإغلاق' => 'closing',
    _ => value.toLowerCase(),
  };

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _replies = await _database.getAllReplies();
    } catch (error) {
      _error = 'تعذر تحميل الردود: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(String category) {
    if (!categories.contains(category)) return;
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> addReply(ReplyModel reply) async {
    await _database.insertReply(reply);
    await load();
  }

  Future<void> editReply(ReplyModel reply) async {
    await _database.updateReply(reply);
    await load();
  }

  Future<void> deleteReply(ReplyModel reply) async {
    if (reply.id == null) return;
    await _database.deleteReply(reply.id!);
    _replies.removeWhere((item) => item.id == reply.id);
    notifyListeners();
  }

  Future<void> toggleFavorite(ReplyModel reply) async {
    if (reply.id == null) return;
    final value = !reply.isFavorite;
    await _database.setFavorite(reply.id!, value);
    _replies =
        _replies
            .map(
              (item) =>
                  item.id == reply.id ? item.copyWith(isFavorite: value) : item,
            )
            .toList();
    notifyListeners();
  }

  Future<void> copyReply(ReplyModel reply, {String? content}) async {
    await Clipboard.setData(ClipboardData(text: content ?? reply.content));
    if (reply.id == null) return;
    await _database.incrementUsage(reply.id!);
    _replies =
        _replies
            .map(
              (item) =>
                  item.id == reply.id
                      ? item.copyWith(usageCount: item.usageCount + 1)
                      : item,
            )
            .toList();
    notifyListeners();
  }

  String exportJson() => const JsonEncoder.withIndent('  ').convert({
    'format': 'customer_quick_replies',
    'version': 1,
    'exportedAt': DateTime.now().toIso8601String(),
    'replies':
        _replies
            .map(
              (reply) => {
                'title': reply.title,
                'content': reply.content,
                'category': reply.category,
                'keywords': reply.keywords,
                'isFavorite': reply.isFavorite,
                'usageCount': reply.usageCount,
              },
            )
            .toList(),
  });

  Future<int> importJson(String source) async {
    final decoded = jsonDecode(source);
    final rawReplies =
        decoded is List
            ? decoded
            : (decoded as Map<String, dynamic>)['replies'];
    if (rawReplies is! List) {
      throw const FormatException(
        'ملف النسخة الاحتياطية لا يحتوي على قائمة ردود صالحة.',
      );
    }
    final imported =
        rawReplies.map((item) {
          if (item is! Map) {
            throw const FormatException('تنسيق أحد الردود غير صالح.');
          }
          final reply = ReplyModel.fromMap(Map<String, Object?>.from(item));
          if (reply.title.trim().isEmpty || reply.content.trim().isEmpty) {
            throw const FormatException('يوجد رد بعنوان أو نص فارغ.');
          }
          return reply;
        }).toList();
    await _database.replaceAll(imported);
    await load();
    return imported.length;
  }
}
