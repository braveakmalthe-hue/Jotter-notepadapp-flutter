import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jotter/models/note.dart';
import 'package:jotter/theme.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onFavoriteToggle,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final noteColor = Color(note.color);
    final dateFormat = DateFormat('MMM d, y');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: noteColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: noteColor.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        padding: AppSpacing.paddingMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    style: context.textStyles.titleMedium?.semiBold,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (note.isFavorite)
                  Icon(
                    Icons.star,
                    color: noteColor,
                    size: 20,
                  ),
              ],
            ),
            if (note.content.isNotEmpty) ...[
              SizedBox(height: AppSpacing.sm),
              Text(
                note.content,
                style: context.textStyles.bodySmall?.withColor(
                  Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateFormat.format(note.updatedAt),
                  style: context.textStyles.labelSmall?.withColor(
                    Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onFavoriteToggle != null)
                      GestureDetector(
                        onTap: onFavoriteToggle,
                        child: Icon(
                          note.isFavorite ? Icons.star : Icons.star_border,
                          size: 20,
                          color: noteColor,
                        ),
                      ),
                    if (onDelete != null) ...[
                      SizedBox(width: AppSpacing.sm),
                      GestureDetector(
                        onTap: onDelete,
                        child: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
