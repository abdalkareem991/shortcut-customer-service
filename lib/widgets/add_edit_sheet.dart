import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/reply_model.dart';
import '../providers/reply_provider.dart';
import '../theme/app_theme.dart';

class AddEditSheet extends StatefulWidget {
  const AddEditSheet({required this.locale, this.reply, super.key});

  final Locale locale;
  final ReplyModel? reply;

  @override
  State<AddEditSheet> createState() => _AddEditSheetState();
}

class _AddEditSheetState extends State<AddEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _keywordsController;
  late String _category;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    final reply = widget.reply;
    final strings = AppStrings(widget.locale);
    _titleController = TextEditingController(
      text: reply == null ? '' : strings.replyTitleText(reply.title),
    );
    _contentController = TextEditingController(
      text: reply == null ? '' : strings.replyContentText(reply.content),
    );
    _keywordsController = TextEditingController(
      text: reply?.keywords.join('، ') ?? '',
    );
    _category = reply?.category ?? 'الترحيب';
    _isFavorite = reply?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _keywordsController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final original = widget.reply;
    Navigator.of(context).pop(
      ReplyModel(
        id: original?.id,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        category: _category,
        keywords:
            _keywordsController.text
                .split(RegExp(r'[,،\n]'))
                .map((value) => value.trim())
                .where((value) => value.isNotEmpty)
                .toSet()
                .toList(),
        isFavorite: _isFavorite,
        usageCount: original?.usageCount ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final isEditing = widget.reply != null;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.cardBorder,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 17),
                Text(
                  isEditing ? strings.editReply : strings.addNewReply,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.replyTitle,
                    hintText: strings.replyTitleHint,
                  ),
                  validator:
                      (value) =>
                          value == null || value.trim().isEmpty
                              ? strings.requiredTitle
                              : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _contentController,
                  minLines: 3,
                  maxLines: 6,
                  decoration: InputDecoration(
                    labelText: strings.replyContent,
                    alignLabelWithHint: true,
                    hintText: strings.replyContentHint,
                  ),
                  validator:
                      (value) =>
                          value == null || value.trim().isEmpty
                              ? strings.requiredContent
                              : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: InputDecoration(labelText: strings.categoryLabel),
                  items:
                      ReplyProvider.categories
                          .where((item) => item != 'الكل' && item != 'المفضلة')
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(strings.category(item)),
                            ),
                          )
                          .toList(),
                  onChanged:
                      (value) => setState(() => _category = value ?? _category),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _keywordsController,
                  decoration: InputDecoration(
                    labelText: strings.keywords,
                    hintText: strings.keywordsHint,
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _isFavorite,
                  activeColor: AppTheme.primary,
                  title: Text(strings.favoriteCheckbox),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged:
                      (value) => setState(() => _isFavorite = value ?? false),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _save,
                  icon: Icon(
                    isEditing ? Icons.check_rounded : Icons.add_rounded,
                  ),
                  label: Text(
                    isEditing ? strings.saveChanges : strings.addReply,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
