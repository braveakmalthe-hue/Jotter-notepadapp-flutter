import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:jotter/services/note_service.dart';
import 'package:jotter/services/folder_service.dart';
import 'package:jotter/widgets/note_card.dart';
import 'package:jotter/widgets/folder_card.dart';
import 'package:jotter/widgets/empty_state.dart';
import 'package:jotter/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primary.withValues(alpha: 0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: Icon(
                  icon,
                  key: ValueKey<bool>(selected),
                  size: 22,
                  color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                ),
              ),
              SizedBox(width: selected ? AppSpacing.xs : 0),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: selected ? 4 : 0,
                  ),
                  child: selected
                      ? Text(
                          label,
                          style: context.textStyles.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/note-editor'),
        icon: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
        label: Text('New Note', style: context.textStyles.labelLarge?.withColor(Theme.of(context).colorScheme.onPrimary)),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: AppSpacing.paddingMd,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Jotter', style: context.textStyles.headlineMedium?.bold),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'Capture your thoughts',
                  style: context.textStyles.bodyMedium?.withColor(
                    Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: Icon(Icons.settings_outlined, color: Theme.of(context).colorScheme.onSurface),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Search notes...',
          prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.onSurfaceVariant),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  onPressed: () => setState(() => _searchQuery = ''),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: Row(
            children: [
              _NavItem(
                icon: Icons.note_outlined,
                label: 'Notes',
                selected: _selectedTab == 0,
                onTap: () => setState(() => _selectedTab = 0),
              ),
              _NavItem(
                icon: Icons.star_outline,
                label: 'Favorites',
                selected: _selectedTab == 1,
                onTap: () => setState(() => _selectedTab = 1),
              ),
              _NavItem(
                icon: Icons.folder_outlined,
                label: 'Folders',
                selected: _selectedTab == 2,
                onTap: () => setState(() => _selectedTab = 2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedTab) {
      case 0:
        return _buildAllNotes();
      case 1:
        return _buildFavorites();
      case 2:
        return _buildFolders();
      default:
        return _buildAllNotes();
    }
  }

  Widget _buildAllNotes() {
    return Consumer<NoteService>(
      builder: (context, noteService, _) {
        final notes = _searchQuery.isEmpty
            ? noteService.activeNotes
            : noteService.searchNotes(_searchQuery);

        if (notes.isEmpty) {
          return EmptyState(
            icon: Icons.note_add_outlined,
            title: _searchQuery.isEmpty ? 'No notes yet' : 'No results found',
            message: _searchQuery.isEmpty
                ? 'Tap the button below to create your first note'
                : 'Try a different search term',
            actionLabel: _searchQuery.isEmpty ? 'Create Note' : null,
            onAction: _searchQuery.isEmpty ? () => context.push('/note-editor') : null,
          );
        }

        return GridView.builder(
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
        );
      },
    );
  }

  Widget _buildFavorites() {
    return Consumer<NoteService>(
      builder: (context, noteService, _) {
        final notes = noteService.favoriteNotes;

        if (notes.isEmpty) {
          return EmptyState(
            icon: Icons.star_outline,
            title: 'No favorites',
            message: 'Star your important notes to see them here',
          );
        }

        return GridView.builder(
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
        );
      },
    );
  }

  Widget _buildFolders() {
    return Consumer<FolderService>(
      builder: (context, folderService, _) {
        final folders = folderService.folders;

        if (folders.isEmpty) {
          return EmptyState(
            icon: Icons.folder_outlined,
            title: 'No folders',
            message: 'Create folders to organize your notes',
            actionLabel: 'Create Folder',
            onAction: () => _showFolderDialog(context),
          );
        }

        return Column(
          children: [
            Expanded(
              child: GridView.builder(
                padding: AppSpacing.paddingMd,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                ),
                itemCount: folders.length,
                itemBuilder: (context, index) {
                  final folder = folders[index];
                  return FolderCard(
                    folder: folder,
                    onTap: () => context.push('/folder/${folder.id}'),
                    onEdit: () => _showFolderDialog(context, folder: folder),
                    onDelete: () => _showDeleteFolderDialog(context, folderService, folder.id),
                  );
                },
              ),
            ),
            Padding(
              padding: AppSpacing.paddingMd,
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showFolderDialog(context),
                  icon: Icon(Icons.add, color: Theme.of(context).colorScheme.primary),
                  label: Text('Create Folder'),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                  ),
                ),
              ),
            ),
          ],
        );
      },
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

  void _showDeleteFolderDialog(BuildContext context, FolderService folderService, String folderId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Folder', style: context.textStyles.titleLarge),
        content: Text('Are you sure you want to delete this folder?', style: context.textStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              folderService.deleteFolder(folderId);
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

  void _showFolderDialog(BuildContext context, {dynamic folder}) {
    context.push('/folder-editor', extra: folder);
  }
}
