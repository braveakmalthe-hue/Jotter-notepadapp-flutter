import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:jotter/models/note.dart';
import 'package:jotter/services/note_service.dart';
import 'package:jotter/services/folder_service.dart';
import 'package:jotter/widgets/color_picker.dart';
import 'package:jotter/theme.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late int _selectedColor;
  String? _selectedFolderId;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
    _selectedColor = widget.note?.color ?? NoteColors.mint.value;
    _selectedFolderId = widget.note?.folderId;
    _isFavorite = widget.note?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.paddingMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitleField(),
                    SizedBox(height: AppSpacing.md),
                    _buildContentField(),
                    SizedBox(height: AppSpacing.xl),
                    _buildOptionsSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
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
          Expanded(
            child: Center(
              child: Text(
                widget.note == null ? 'New Note' : 'Edit Note',
                style: context.textStyles.titleLarge?.semiBold,
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: _saveNote,
            icon: Icon(Icons.check, color: Theme.of(context).colorScheme.onPrimary),
            label: Text('Save', style: context.textStyles.labelLarge?.withColor(Theme.of(context).colorScheme.onPrimary)),
            style: FilledButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleField() {
    return TextField(
      controller: _titleController,
      style: context.textStyles.headlineSmall?.semiBold,
      decoration: InputDecoration(
        hintText: 'Note title',
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
      ),
      textCapitalization: TextCapitalization.sentences,
    );
  }

  Widget _buildContentField() {
    return TextField(
      controller: _contentController,
      style: context.textStyles.bodyLarge,
      maxLines: null,
      minLines: 10,
      decoration: InputDecoration(
        hintText: 'Start writing...',
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
      ),
      textCapitalization: TextCapitalization.sentences,
    );
  }

  Widget _buildOptionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Color', style: context.textStyles.titleMedium?.semiBold),
        SizedBox(height: AppSpacing.md),
        ColorPickerWidget(
          selectedColor: _selectedColor,
          onColorSelected: (color) => setState(() => _selectedColor = color),
        ),
        SizedBox(height: AppSpacing.xl),
        Text('Folder', style: context.textStyles.titleMedium?.semiBold),
        SizedBox(height: AppSpacing.md),
        _buildFolderDropdown(),
        SizedBox(height: AppSpacing.xl),
        _buildFavoriteToggle(),
      ],
    );
  }

  Widget _buildFolderDropdown() {
    return Consumer<FolderService>(
      builder: (context, folderService, _) {
        final folders = folderService.folders;
        
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: DropdownButton<String?>(
            value: _selectedFolderId,
            isExpanded: true,
            underline: SizedBox(),
            hint: Text('No folder', style: context.textStyles.bodyMedium),
            items: [
              DropdownMenuItem(
                value: null,
                child: Text('No folder', style: context.textStyles.bodyMedium),
              ),
              ...folders.map((folder) => DropdownMenuItem(
                value: folder.id,
                child: Row(
                  children: [
                    Icon(Icons.folder_rounded, color: Color(folder.color), size: 20),
                    SizedBox(width: AppSpacing.sm),
                    Text(folder.name, style: context.textStyles.bodyMedium),
                  ],
                ),
              )),
            ],
            onChanged: (value) => setState(() => _selectedFolderId = value),
          ),
        );
      },
    );
  }

  Widget _buildFavoriteToggle() {
    return GestureDetector(
      onTap: () => setState(() => _isFavorite = !_isFavorite),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        padding: AppSpacing.paddingMd,
        child: Row(
          children: [
            Icon(
              _isFavorite ? Icons.star : Icons.star_border,
              color: _isFavorite ? Color(_selectedColor) : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text('Mark as favorite', style: context.textStyles.bodyMedium?.semiBold),
            ),
            Switch(
              value: _isFavorite,
              onChanged: (value) => setState(() => _isFavorite = value),
              activeColor: Color(_selectedColor),
            ),
          ],
        ),
      ),
    );
  }

  void _saveNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty) {
      context.pop();
      return;
    }

    final noteService = context.read<NoteService>();
    final now = DateTime.now();

    final note = Note(
      id: widget.note?.id ?? const Uuid().v4(),
      title: title.isEmpty ? 'Untitled' : title,
      content: content,
      color: _selectedColor,
      folderId: _selectedFolderId,
      isFavorite: _isFavorite,
      isArchived: widget.note?.isArchived ?? false,
      createdAt: widget.note?.createdAt ?? now,
      updatedAt: now,
    );

    if (widget.note == null) {
      noteService.addNote(note);
    } else {
      noteService.updateNote(note);
    }

    context.pop();
  }
}
