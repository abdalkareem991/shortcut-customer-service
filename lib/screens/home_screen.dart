import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/reply_model.dart';
import '../providers/reply_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/add_edit_sheet.dart';
import '../widgets/reply_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.onToggleLocale, super.key});

  final VoidCallback onToggleLocale;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  bool _backupBusy = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _editReply({ReplyModel? reply}) async {
    final strings = AppStrings.of(context);
    final result = await showModalBottomSheet<ReplyModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      backgroundColor: AppTheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => AddEditSheet(
        reply: reply,
        locale: Localizations.localeOf(sheetContext),
      ),
    );
    if (!mounted || result == null) return;
    final provider = context.read<ReplyProvider>();
    await (reply == null
        ? provider.addReply(result)
        : provider.editReply(result));
    if (mounted) {
      _showMessage(reply == null ? strings.replyAdded : strings.changesSaved);
    }
  }

  Future<void> _deleteReply(ReplyModel reply) async {
    final strings = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(strings.deleteConfirmationTitle),
            content: Text(
              strings.deleteConfirmationBody(
                strings.replyTitleText(reply.title),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                ),
                child: Text(strings.delete),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<ReplyProvider>().deleteReply(reply);
    if (mounted) _showMessage(strings.replyDeleted);
  }

  Future<void> _copyReply(ReplyModel reply) async {
    try {
      final strings = AppStrings.of(context);
      await context.read<ReplyProvider>().copyReply(
        reply,
        content: strings.replyContentText(reply.content),
      );
      if (mounted) _showMessage(strings.replyCopied);
    } catch (_) {
      if (mounted) _showMessage(AppStrings.of(context).copyFailed);
    }
  }

  Future<void> _exportBackup() async {
    if (_backupBusy) return;
    final strings = AppStrings.of(context);
    setState(() => _backupBusy = true);
    try {
      final json = context.read<ReplyProvider>().exportJson();
      final path = await FilePicker.platform.saveFile(
        dialogTitle: strings.exportTitle,
        fileName: 'customer_quick_replies_backup.json',
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: utf8.encode(json),
      );
      if (mounted && path != null) _showMessage(strings.exportSuccess);
    } catch (error) {
      if (mounted) _showMessage(strings.backupExportFailure(error));
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _importBackup() async {
    if (_backupBusy) return;
    final strings = AppStrings.of(context);
    try {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: strings.importTitle,
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final bytes = result.files.single.bytes;
      if (bytes == null) throw const FormatException();
      final confirmed = await showDialog<bool>(
        context: context,
        builder:
            (dialogContext) => AlertDialog(
              title: Text(strings.restoreTitle),
              content: Text(strings.restoreBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(strings.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                  ),
                  child: Text(strings.restore),
                ),
              ],
            ),
      );
      if (confirmed != true || !mounted) return;
      setState(() => _backupBusy = true);
      final count = await context.read<ReplyProvider>().importJson(
        utf8.decode(bytes),
      );
      if (mounted) _showMessage(strings.restoreSuccess(count));
    } catch (error) {
      if (mounted) _showMessage(strings.backupImportFailure(error));
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.appName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            Text(
              strings.tagline,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: widget.onToggleLocale,
            child: Text(
              strings.languageButton,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          if (_backupBusy)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else ...[
            IconButton(
              tooltip: strings.importBackup,
              onPressed: _importBackup,
              icon: const Icon(Icons.file_upload_outlined),
            ),
            IconButton(
              tooltip: strings.exportBackup,
              onPressed: _exportBackup,
              icon: const Icon(Icons.file_download_outlined),
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      context.read<ReplyProvider>().setSearchQuery(value);
                      setState(() {});
                    },
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: strings.searchHint,
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppTheme.primary,
                      ),
                      suffixIcon:
                          _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                tooltip: strings.clearSearch,
                                onPressed: () {
                                  _searchController.clear();
                                  context.read<ReplyProvider>().setSearchQuery(
                                    '',
                                  );
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 46,
                  child: Consumer<ReplyProvider>(
                    builder:
                        (context, provider, _) => ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: ReplyProvider.categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final category = ReplyProvider.categories[index];
                            final selected =
                                provider.selectedCategory == category;
                            return ChoiceChip(
                              label: Text(strings.category(category)),
                              selected: selected,
                              showCheckmark: false,
                              onSelected:
                                  (_) => provider.selectCategory(category),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color:
                                    selected
                                        ? AppTheme.background
                                        : AppTheme.textSecondary,
                              ),
                              selectedColor: AppTheme.primary,
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color:
                                    selected
                                        ? AppTheme.primary
                                        : AppTheme.cardBorder,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                              ),
                            );
                          },
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Consumer<ReplyProvider>(
                    builder: (context, provider, _) {
                      if (provider.isLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.primary,
                          ),
                        );
                      }
                      if (provider.error != null) {
                        return _EmptyState(
                          icon: Icons.error_outline_rounded,
                          title: strings.loadFailureTitle,
                          subtitle: strings.loadFailure,
                        );
                      }
                      final replies = provider.visibleReplies;
                      if (replies.isEmpty) {
                        return _EmptyState(
                          icon:
                              provider.searchQuery.isEmpty
                                  ? Icons.inbox_outlined
                                  : Icons.search_off_rounded,
                          title:
                              provider.searchQuery.isEmpty
                                  ? strings.noRepliesTitle
                                  : strings.noMatchTitle,
                          subtitle:
                              provider.searchQuery.isEmpty
                                  ? strings.noRepliesBody
                                  : strings.noMatchBody,
                        );
                      }
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          Widget buildCard(int index) {
                            final reply = replies[index];
                            return ReplyCard(
                              key: ValueKey(reply.id),
                              reply: reply,
                              onCopy: () => _copyReply(reply),
                              onEdit: () => _editReply(reply: reply),
                              onDelete: () => _deleteReply(reply),
                              onFavorite:
                                  () => context
                                      .read<ReplyProvider>()
                                      .toggleFavorite(reply),
                            );
                          }

                          if (constraints.maxWidth < 600) {
                            return ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                2,
                                20,
                                100,
                              ),
                              itemCount: replies.length,
                              separatorBuilder:
                                  (_, __) => const SizedBox(height: 11),
                              itemBuilder: (context, index) => buildCard(index),
                            );
                          }

                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(24, 4, 24, 100),
                            itemCount: replies.length,
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 440,
                                  mainAxisExtent: 240,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                ),
                            itemBuilder: (context, index) => buildCard(index),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editReply(),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          strings.newReply,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 54, color: AppTheme.primary.withValues(alpha: 0.65)),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    ),
  );
}
