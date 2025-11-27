import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:jotter/models/folder.dart';
import 'package:jotter/services/storage_service.dart';
import 'package:jotter/theme.dart';

class FolderService extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final List<Folder> _folders = [];
  bool _isLoading = false;

  List<Folder> get folders => _folders;
  bool get isLoading => _isLoading;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final foldersData = await _storageService.loadFolders();
      if (foldersData.isEmpty) {
        await _loadSampleData();
      } else {
        _folders.clear();
        _folders.addAll(foldersData.map((data) => Folder.fromJson(data)));
      }
    } catch (e) {
      debugPrint('Error initializing folders: $e');
      await _loadSampleData();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadSampleData() async {
    final now = DateTime.now();
    final sampleFolders = [
      Folder(
        id: const Uuid().v4(),
        name: '📚 Personal',
        color: NoteColors.mint.value,
        noteCount: 0,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now.subtract(const Duration(days: 10)),
      ),
      Folder(
        id: const Uuid().v4(),
        name: '💼 Work',
        color: NoteColors.coral.value,
        noteCount: 0,
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 8)),
      ),
      Folder(
        id: const Uuid().v4(),
        name: '🎯 Goals',
        color: NoteColors.lavender.value,
        noteCount: 0,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
    ];

    _folders.addAll(sampleFolders);
    await _saveToStorage();
  }

  Future<void> _saveToStorage() async {
    await _storageService.saveFolders(_folders.map((f) => f.toJson()).toList());
  }

  Future<void> addFolder(Folder folder) async {
    _folders.add(folder);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> updateFolder(Folder folder) async {
    final index = _folders.indexWhere((f) => f.id == folder.id);
    if (index != -1) {
      _folders[index] = folder.copyWith(updatedAt: DateTime.now());
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> deleteFolder(String id) async {
    _folders.removeWhere((f) => f.id == id);
    await _saveToStorage();
    notifyListeners();
  }

  void updateNoteCount(String folderId, int count) {
    final index = _folders.indexWhere((f) => f.id == folderId);
    if (index != -1) {
      _folders[index] = _folders[index].copyWith(noteCount: count);
      _saveToStorage();
      notifyListeners();
    }
  }

  Folder? getFolderById(String id) {
    try {
      return _folders.firstWhere((f) => f.id == id);
    } catch (e) {
      return null;
    }
  }
}
