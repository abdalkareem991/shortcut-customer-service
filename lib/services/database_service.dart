import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/reply_model.dart';

class DatabaseService {
  static const _databaseName = 'customer_replies.db';
  static const _table = 'replies';
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = p.join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
        CREATE TABLE $_table (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          category TEXT NOT NULL,
          keywords TEXT NOT NULL DEFAULT '[]',
          isFavorite INTEGER NOT NULL DEFAULT 0,
          usageCount INTEGER NOT NULL DEFAULT 0
        )
      ''');
        final batch = db.batch();
        for (final reply in _defaults) {
          batch.insert(_table, reply.toMap(includeId: false));
        }
        await batch.commit(noResult: true);
      },
    );
    return _database!;
  }

  Future<List<ReplyModel>> getAllReplies() async {
    final db = await database;
    final rows = await db.query(
      _table,
      orderBy: 'isFavorite DESC, usageCount DESC, id DESC',
    );
    return rows.map(ReplyModel.fromMap).toList(growable: false);
  }

  Future<int> insertReply(ReplyModel reply) async =>
      (await database).insert(_table, reply.toMap(includeId: false));

  Future<void> updateReply(ReplyModel reply) async {
    if (reply.id == null) throw ArgumentError('لا يمكن تعديل رد دون معرّف.');
    await (await database).update(
      _table,
      reply.toMap(includeId: false),
      where: 'id = ?',
      whereArgs: [reply.id],
    );
  }

  Future<void> deleteReply(int id) async =>
      (await database).delete(_table, where: 'id = ?', whereArgs: [id]);

  Future<void> incrementUsage(int id) async => (await database).rawUpdate(
    'UPDATE $_table SET usageCount = usageCount + 1 WHERE id = ?',
    [id],
  );

  Future<void> setFavorite(int id, bool value) async => (await database).update(
    _table,
    {'isFavorite': value ? 1 : 0},
    where: 'id = ?',
    whereArgs: [id],
  );

  Future<void> replaceAll(List<ReplyModel> replies) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(_table);
      final batch = txn.batch();
      for (final reply in replies) {
        batch.insert(_table, reply.toMap(includeId: false));
      }
      await batch.commit(noResult: true);
    });
  }

  static const List<ReplyModel> _defaults = [
    ReplyModel(
      title: 'ترحيب بالعميل',
      content: 'أهلاً وسهلاً بك! يسعدنا خدمتك. كيف يمكننا مساعدتك اليوم؟',
      category: 'الترحيب',
      keywords: ['أهلاً', 'مرحباً', 'بداية'],
    ),
    ReplyModel(
      title: 'شكراً لتواصلك',
      content:
          'شكراً لتواصلك معنا. نحن هنا لمساعدتك والإجابة عن جميع استفساراتك.',
      category: 'الترحيب',
      keywords: ['شكراً', 'تواصل'],
    ),
    ReplyModel(
      title: 'طلب رقم الطلب',
      content:
          'يسعدني متابعة ذلك لك. هل يمكنك تزويدي برقم الطلب أو رقم الهاتف المسجل؟',
      category: 'الاستفسارات',
      keywords: ['رقم الطلب', 'متابعة'],
    ),
    ReplyModel(
      title: 'التحقق من التفاصيل',
      content:
          'لأتمكن من مساعدتك بشكل أفضل، هل يمكنك توضيح المزيد من التفاصيل؟',
      category: 'الاستفسارات',
      keywords: ['تفاصيل', 'معلومات'],
    ),
    ReplyModel(
      title: 'نعتذر عن الإزعاج',
      content:
          'نعتذر لك عن التجربة غير المرضية، ونقدّر تنبيهك لنا. سنعمل على معالجة الأمر في أسرع وقت.',
      category: 'الشكاوى',
      keywords: ['اعتذار', 'مشكلة', 'شكوى'],
    ),
    ReplyModel(
      title: 'تم تصعيد الشكوى',
      content:
          'تم تسجيل ملاحظتك وإحالتها إلى الفريق المختص، وسنتواصل معك فور توفر تحديث.',
      category: 'الشكاوى',
      keywords: ['تصعيد', 'متابعة'],
    ),
    ReplyModel(
      title: 'خيارات الدفع',
      content:
          'يمكنك الدفع باستخدام البطاقات البنكية أو وسائل الدفع الإلكتروني المتاحة عند إتمام الطلب.',
      category: 'الدفع',
      keywords: ['بطاقة', 'دفع', 'فاتورة'],
    ),
    ReplyModel(
      title: 'تأكيد استلام الدفع',
      content: 'تم استلام دفعتك بنجاح. شكراً لك، وسيصلك تأكيد الطلب قريباً.',
      category: 'الدفع',
      keywords: ['تم الدفع', 'تأكيد'],
    ),
    ReplyModel(
      title: 'إنهاء المحادثة',
      content: 'هل يمكنني مساعدتك في أي شيء آخر؟ يسعدنا خدمتك دائماً.',
      category: 'الإغلاق',
      keywords: ['ختام', 'مساعدة'],
    ),
    ReplyModel(
      title: 'وداعاً',
      content: 'شكراً لتواصلك معنا. نتمنى لك يوماً سعيداً، وفي خدمتك دائماً!',
      category: 'الإغلاق',
      keywords: ['وداع', 'ختام'],
    ),
  ];
}
