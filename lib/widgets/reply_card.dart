import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/reply_model.dart';
import '../theme/app_theme.dart';

class ReplyCard extends StatelessWidget {
  const ReplyCard({
    required this.reply,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
    required this.onFavorite,
    super.key,
  });

  final ReplyModel reply;
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onCopy,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.replyTitleText(reply.title),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip:
                        reply.isFavorite
                            ? strings.removeFavorite
                            : strings.addFavorite,
                    visualDensity: VisualDensity.compact,
                    onPressed: onFavorite,
                    icon: Icon(
                      reply.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color:
                          reply.isFavorite
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                      size: 21,
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: strings.replyOptions,
                    padding: EdgeInsets.zero,
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder:
                        (_) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text(strings.editReply),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(strings.deleteReply),
                          ),
                        ],
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                strings.replyContentText(reply.content),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  height: 1.6,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      strings.category(reply.category),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.content_copy_rounded,
                    size: 15,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    strings.usageCount(reply.usageCount),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: AppTheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
