import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:jotter/services/note_service.dart';
import 'package:jotter/services/folder_service.dart';
import 'package:jotter/services/theme_service.dart';
import 'package:jotter/theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: ListView(
                padding: AppSpacing.paddingMd,
                children: [
                  _buildAppearanceSection(context),
                  SizedBox(height: AppSpacing.xl),
                  _buildStatsSection(context),
                  SizedBox(height: AppSpacing.xl),
                  _buildAboutSection(context),
                  SizedBox(height: AppSpacing.xl),
                  _buildDataSection(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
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
          Text('Settings', style: context.textStyles.titleLarge?.semiBold),
        ],
      ),
    );
  }

  Widget _buildAppearanceSection(BuildContext context) {
    final themeService = context.watch<ThemeService>();
    final mode = themeService.themeMode;

    Widget modeChip(IconData icon, String label, ThemeMode value) {
      final selected = mode == value;
      return ChoiceChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: selected
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onSurface),
            SizedBox(width: 8),
            Text(
              label,
              style: context.textStyles.labelLarge?.withColor(
                selected
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
        selected: selected,
        onSelected: (_) => themeService.setThemeMode(value),
        selectedColor: Theme.of(context).colorScheme.primary,
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: StadiumBorder(),
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      );
    }

    return Container
    (
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.brightness_6_outlined, color: Theme.of(context).colorScheme.onSurface),
              SizedBox(width: AppSpacing.sm),
              Text('Appearance', style: context.textStyles.titleMedium?.semiBold),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              modeChip(Icons.brightness_auto, 'System', ThemeMode.system),
              modeChip(Icons.light_mode, 'Light', ThemeMode.light),
              modeChip(Icons.dark_mode, 'Dark', ThemeMode.dark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    return Consumer2<NoteService, FolderService>(
      builder: (context, noteService, folderService, _) {
        return Container(
          padding: AppSpacing.paddingMd,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.analytics_outlined, color: Theme.of(context).colorScheme.onPrimaryContainer),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    'Statistics',
                    style: context.textStyles.titleMedium?.semiBold.withColor(Theme.of(context).colorScheme.onPrimaryContainer),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.note_outlined,
                      noteService.activeNotes.length.toString(),
                      'Notes',
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.folder_outlined,
                      folderService.folders.length.toString(),
                      'Folders',
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.star_outline,
                      noteService.favoriteNotes.length.toString(),
                      'Favorites',
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.archive_outlined,
                      noteService.archivedNotes.length.toString(),
                      'Archived',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(BuildContext context, IconData icon, String value, String label) {
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 32),
          SizedBox(height: AppSpacing.sm),
          Text(value, style: context.textStyles.headlineSmall?.bold),
          Text(label, style: context.textStyles.bodySmall?.withColor(Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Theme.of(context).colorScheme.onSurface),
              SizedBox(width: AppSpacing.sm),
              Text('About', style: context.textStyles.titleMedium?.semiBold),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          _buildSettingTile(
            context,
            Icons.article_outlined,
            'App Name',
            'Jotter',
          ),
          _buildSettingTile(
            context,
            Icons.info_outline,
            'Version',
            '1.0.0',
          ),
          _buildSettingTile(
            context,
            Icons.description_outlined,
            'Description',
            'A beautiful notepad app for Android',
          ),
        ],
      ),
    );
  }

  Widget _buildDataSection(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.storage_outlined, color: Theme.of(context).colorScheme.onSurface),
              SizedBox(width: AppSpacing.sm),
              Text('Data', style: context.textStyles.titleMedium?.semiBold),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showClearDataDialog(context),
              icon: Icon(Icons.delete_sweep_outlined, color: Theme.of(context).colorScheme.error),
              label: Text('Clear All Data', style: context.textStyles.labelLarge?.withColor(Theme.of(context).colorScheme.error)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Theme.of(context).colorScheme.error),
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, IconData icon, String title, String subtitle) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.textStyles.bodySmall?.withColor(Theme.of(context).colorScheme.onSurfaceVariant)),
                Text(subtitle, style: context.textStyles.bodyMedium?.semiBold),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear All Data', style: context.textStyles.titleLarge),
        content: Text(
          'This will permanently delete all your notes and folders. This action cannot be undone.',
          style: context.textStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<NoteService>().initialize();
              context.read<FolderService>().initialize();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('All data cleared')),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text('Clear Data'),
          ),
        ],
      ),
    );
  }
}
