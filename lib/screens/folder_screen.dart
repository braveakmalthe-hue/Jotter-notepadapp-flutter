import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:jotter/services/note_service.dart';
import 'package:jotter/services/folder_service.dart';
import 'package:jotter/widgets/note_card.dart';
import 'package:jotter/widgets/empty_state.dart';
import 'package:jotter/theme.dart';

class FolderScreen extends StatelessWidget {
  final String folderId;

  const FolderScreen({super.key, required this.folderId});

  @override
  Widget build(BuildContext context) {
    return Consumer2<NoteService, FolderService>(
      builder: (context, noteService, folderService, _) {
        final folder = folderService.getFolderById(folderId);
        if (folder == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Folder not found'),
            ),
            body: EmptyState(
              icon: Icons.error_outline,
              title: 'Folder not found',
              message: 'This folder may have been deleted',
            ),
          );
        }

        final notes = noteService.getNotesByFolder(folderId);
        
        WidgetsBinding.instance.addPostFrameCallback((_) {
          folderService.updateNoteCount(folderId, notes.length);
        });

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _buildAppBar(context, folder.name, Color(folder.color)),
                Expanded(
                  child: notes.isEmpty
                      ? EmptyState(
                          icon: Icons.note_add_outlined,
                          title: 'No notes in this folder',
                          message: 'Create notes and assign them to this folder',
                          actionLabel: 'Create Note',
                          onAction: () => context.push('/note-editor'),
                        )
                      : GridView.builder(
                          padding: AppSpacing.paddingMd,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.85,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                          ),
                          itemCount: notes.length,
                          itemBuilder: (context, index) {
                            final note = notes[index];
                            return NoteCard(
                              note: note,
                              onTap: () => context.push('/note-editor', extra: note),
                              onFavoriteToggle: () => noteService.toggleFavorite(note.id),
                              onDelete: () => _showDeleteDialog(context, noteService, note.id),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push('/note-editor'),
            icon: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
            label: Text('New Note', style: context.textStyles.labelLarge?.withColor(Theme.of(context).colorScheme.onPrimary)),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, String name, Color color) {
    return Padding(
      padding: AppSpacing.paddingMd,
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Container(
            padding: EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(Icons.folder_rounded, color: color, size: 24),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              name,
              style: context.textStyles.titleLarge?.semiBold,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, NoteService noteService, String noteId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Note', style: context.textStyles.titleLarge),
        content: Text('Are you sure you want to delete this note?', style: context.textStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              noteService.deleteNote(noteId);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }
}
