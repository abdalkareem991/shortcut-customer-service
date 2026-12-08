import 'package:flutter/widgets.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;
  bool get isArabic => locale.languageCode == 'ar';

  static AppStrings of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context));

  String get appName => isArabic ? 'ردودي السريعة' : 'Quick Replies';
  String get tagline =>
      isArabic ? 'كل إجابة قريبة منك' : 'Every answer, close at hand';
  String get languageButton => isArabic ? 'EN' : 'عربي';
  String get all => isArabic ? 'الكل' : 'All';
  String get favorites => isArabic ? 'المفضلة' : 'Favorites';
  String get welcome => isArabic ? 'الترحيب' : 'Welcome';
  String get inquiries => isArabic ? 'الاستفسارات' : 'Inquiries';
  String get complaints => isArabic ? 'الشكاوى' : 'Complaints';
  String get payment => isArabic ? 'الدفع' : 'Payments';
  String get closing => isArabic ? 'الإغلاق' : 'Closing';

  String category(String value) => switch (value) {
    'الكل' => all,
    'المفضلة' => favorites,
    'الترحيب' => welcome,
    'الاستفسارات' => inquiries,
    'الشكاوى' => complaints,
    'الدفع' => payment,
    'الإغلاق' => closing,
    _ => value,
  };

  String replyTitleText(String value) {
    if (isArabic) return value;
    return const {
          'ترحيب بالعميل': 'Welcome the customer',
          'شكراً لتواصلك': 'Thank you for contacting us',
          'طلب رقم الطلب': 'Ask for the order number',
          'التحقق من التفاصيل': 'Confirm the details',
          'نعتذر عن الإزعاج': 'Apologize for the inconvenience',
          'تم تصعيد الشكوى': 'Complaint escalated',
          'خيارات الدفع': 'Payment options',
          'تأكيد استلام الدفع': 'Payment received',
          'إنهاء المحادثة': 'End the conversation',
          'وداعاً': 'Goodbye',
        }[value] ??
        value;
  }

  String replyContentText(String value) {
    if (isArabic) return value;
    return const {
          'أهلاً وسهلاً بك! يسعدنا خدمتك. كيف يمكننا مساعدتك اليوم؟':
              'Welcome! We are happy to help. How can we assist you today?',
          'شكراً لتواصلك معنا. نحن هنا لمساعدتك والإجابة عن جميع استفساراتك.':
              'Thank you for contacting us. We are here to help and answer your questions.',
          'يسعدني متابعة ذلك لك. هل يمكنك تزويدي برقم الطلب أو رقم الهاتف المسجل؟':
              'I would be happy to follow up. Could you share your order number or registered phone number?',
          'لأتمكن من مساعدتك بشكل أفضل، هل يمكنك توضيح المزيد من التفاصيل؟':
              'To help you better, could you please share a few more details?',
          'نعتذر لك عن التجربة غير المرضية، ونقدّر تنبيهك لنا. سنعمل على معالجة الأمر في أسرع وقت.':
              'We are sorry your experience did not meet expectations. Thank you for letting us know; we will work to resolve this as soon as possible.',
          'تم تسجيل ملاحظتك وإحالتها إلى الفريق المختص، وسنتواصل معك فور توفر تحديث.':
              'Your feedback has been recorded and sent to the relevant team. We will contact you as soon as there is an update.',
          'يمكنك الدفع باستخدام البطاقات البنكية أو وسائل الدفع الإلكتروني المتاحة عند إتمام الطلب.':
              'You can pay by bank card or any electronic payment method available at checkout.',
          'تم استلام دفعتك بنجاح. شكراً لك، وسيصلك تأكيد الطلب قريباً.':
              'Your payment was received successfully. Thank you; your order confirmation will arrive shortly.',
          'هل يمكنني مساعدتك في أي شيء آخر؟ يسعدنا خدمتك دائماً.':
              'Can I help you with anything else? We are always happy to assist.',
          'شكراً لتواصلك معنا. نتمنى لك يوماً سعيداً، وفي خدمتك دائماً!':
              'Thank you for contacting us. Have a lovely day. We are always here to help!',
        }[value] ??
        value;
  }

  String get removeFavorite =>
      isArabic ? 'إزالة من المفضلة' : 'Remove from favorites';
  String get addFavorite => isArabic ? 'إضافة إلى المفضلة' : 'Add to favorites';
  String get replyOptions => isArabic ? 'خيارات الرد' : 'Reply options';
  String get editReply => isArabic ? 'تعديل الرد' : 'Edit reply';
  String get deleteReply => isArabic ? 'حذف الرد' : 'Delete reply';
  String usageCount(int count) =>
      isArabic ? '$count استخدام' : '$count ${count == 1 ? 'use' : 'uses'}';

  String get addNewReply => isArabic ? 'إضافة رد جديد' : 'Add a reply';
  String get replyTitle => isArabic ? 'عنوان الرد' : 'Reply title';
  String get replyTitleHint =>
      isArabic ? 'مثال: طلب رقم الطلب' : 'e.g. Ask for order number';
  String get requiredTitle =>
      isArabic ? 'أدخل عنواناً مختصراً' : 'Enter a short title';
  String get replyContent => isArabic ? 'نص الرد' : 'Reply text';
  String get replyContentHint =>
      isArabic
          ? 'اكتب الرد الذي سيظهر للعميل'
          : 'Write the message to send to the customer';
  String get requiredContent =>
      isArabic ? 'أدخل نص الرد' : 'Enter the reply text';
  String get categoryLabel => isArabic ? 'التصنيف' : 'Category';
  String get keywords =>
      isArabic ? 'الكلمات المفتاحية (اختياري)' : 'Keywords (optional)';
  String get keywordsHint =>
      isArabic ? 'افصل بينها بفاصلة' : 'Separate with commas';
  String get favoriteCheckbox =>
      isArabic ? 'إضافة إلى المفضلة' : 'Add to favorites';
  String get saveChanges => isArabic ? 'حفظ التعديلات' : 'Save changes';
  String get addReply => isArabic ? 'إضافة الرد' : 'Add reply';
  String get replyAdded => isArabic ? 'تمت إضافة الرد بنجاح' : 'Reply added';
  String get changesSaved => isArabic ? 'تم حفظ التعديلات' : 'Changes saved';
  String get deleteConfirmationTitle =>
      isArabic ? 'حذف الرد؟' : 'Delete reply?';
  String deleteConfirmationBody(String title) =>
      isArabic
          ? 'سيتم حذف «$title» نهائياً من جهازك.'
          : '“$title” will be permanently deleted from this device.';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get delete => isArabic ? 'حذف' : 'Delete';
  String get replyDeleted => isArabic ? 'تم حذف الرد' : 'Reply deleted';
  String get replyCopied => isArabic ? 'تم نسخ الرد بنجاح!' : 'Reply copied!';
  String get copyFailed =>
      isArabic
          ? 'تعذر نسخ الرد، حاول مرة أخرى'
          : 'Could not copy the reply. Try again.';

  String get exportTitle =>
      isArabic ? 'حفظ نسخة الردود الاحتياطية' : 'Save replies backup';
  String get exportSuccess =>
      isArabic ? 'تم تصدير النسخة الاحتياطية بنجاح' : 'Backup exported';
  String backupExportFailure(Object error) =>
      isArabic
          ? 'تعذر تصدير النسخة: $error'
          : 'Could not export backup: $error';
  String get importTitle =>
      isArabic ? 'اختر ملف النسخة الاحتياطية' : 'Choose a backup file';
  String get fileReadFailure =>
      isArabic
          ? 'تعذرت قراءة الملف المحدد.'
          : 'Could not read the selected file.';
  String get restoreTitle =>
      isArabic ? 'استعادة نسخة احتياطية؟' : 'Restore backup?';
  String get restoreBody =>
      isArabic
          ? 'سيؤدي الاستيراد إلى استبدال جميع الردود الحالية بالردود الموجودة في الملف.'
          : 'Importing will replace all current replies with the replies in this file.';
  String get restore => isArabic ? 'استعادة' : 'Restore';
  String restoreSuccess(int count) =>
      isArabic
          ? 'تم استعادة $count من الردود'
          : '$count ${count == 1 ? 'reply' : 'replies'} restored';
  String backupImportFailure(Object error) {
    if (error is FormatException) {
      return isArabic
          ? 'ملف النسخة الاحتياطية غير صالح.'
          : 'The backup file is invalid.';
    }
    return isArabic
        ? 'تعذر استيراد النسخة: $error'
        : 'Could not import backup: $error';
  }

  String get searchHint =>
      isArabic
          ? 'ابحث في الردود والكلمات المفتاحية'
          : 'Search replies and keywords';
  String get clearSearch => isArabic ? 'مسح البحث' : 'Clear search';
  String get importBackup =>
      isArabic ? 'استيراد نسخة احتياطية' : 'Import backup';
  String get exportBackup => isArabic ? 'تصدير نسخة احتياطية' : 'Export backup';
  String get loadFailureTitle =>
      isArabic ? 'تعذر فتح الردود' : 'Could not load replies';
  String get loadFailure =>
      isArabic ? 'تعذر تحميل الردود.' : 'Could not load replies.';
  String get noRepliesTitle =>
      isArabic ? 'لا توجد ردود هنا' : 'No replies here';
  String get noRepliesBody =>
      isArabic
          ? 'أضف ردك الأول باستخدام الزر أدناه.'
          : 'Add your first reply using the button below.';
  String get noMatchTitle =>
      isArabic ? 'لم نعثر على رد مطابق' : 'No matching replies';
  String get noMatchBody =>
      isArabic
          ? 'جرّب كلمات بحث أخرى أو غيّر التصنيف.'
          : 'Try another search or choose a different category.';
  String get newReply => isArabic ? 'رد جديد' : 'New reply';
}
