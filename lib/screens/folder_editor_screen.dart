import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:jotter/models/folder.dart';
import 'package:jotter/services/folder_service.dart';
import 'package:jotter/widgets/color_picker.dart';
import 'package:jotter/theme.dart';

class FolderEditorScreen extends StatefulWidget {
  final Folder? folder;

  const FolderEditorScreen({super.key, this.folder});

  @override
  State<FolderEditorScreen> createState() => _FolderEditorScreenState();
}

class _FolderEditorScreenState extends State<FolderEditorScreen> {
  late TextEditingController _nameController;
  late int _selectedColor;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.folder?.name ?? '');
    _selectedColor = widget.folder?.color ?? NoteColors.mint.value;
  }

  @override
  void dispose() {
    _nameController.dispose();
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
                    _buildNameField(),
                    SizedBox(height: AppSpacing.xl),
                    Text('Color', style: context.textStyles.titleMedium?.semiBold),
                    SizedBox(height: AppSpacing.md),
                    ColorPickerWidget(
                      selectedColor: _selectedColor,
                      onColorSelected: (color) => setState(() => _selectedColor = color),
                    ),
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
                widget.folder == null ? 'New Folder' : 'Edit Folder',
                style: context.textStyles.titleLarge?.semiBold,
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: _saveFolder,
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

  Widget _buildNameField() {
    return TextField(
      controller: _nameController,
      style: context.textStyles.titleLarge?.semiBold,
      decoration: InputDecoration(
        labelText: 'Folder name',
        hintText: 'Enter folder name',
        prefixIcon: Icon(Icons.folder_rounded, color: Color(_selectedColor)),
      ),
      textCapitalization: TextCapitalization.words,
    );
  }

  void _saveFolder() {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a folder name')),
      );
      return;
    }

    final folderService = context.read<FolderService>();
    final now = DateTime.now();

    final folder = Folder(
      id: widget.folder?.id ?? const Uuid().v4(),
      name: name,
      color: _selectedColor,
      noteCount: widget.folder?.noteCount ?? 0,
      createdAt: widget.folder?.createdAt ?? now,
      updatedAt: now,
    );

    if (widget.folder == null) {
      folderService.addFolder(folder);
    } else {
      folderService.updateFolder(folder);
    }

    context.pop();
  }
}
