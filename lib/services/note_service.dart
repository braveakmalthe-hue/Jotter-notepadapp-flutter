import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:jotter/models/note.dart';
import 'package:jotter/services/storage_service.dart';
import 'package:jotter/theme.dart';

class NoteService extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final List<Note> _notes = [];
  bool _isLoading = false;

  List<Note> get notes => _notes;
  bool get isLoading => _isLoading;

  List<Note> get activeNotes => _notes.where((n) => !n.isArchived).toList();
  List<Note> get archivedNotes => _notes.where((n) => n.isArchived).toList();
  List<Note> get favoriteNotes => _notes.where((n) => n.isFavorite && !n.isArchived).toList();

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final notesData = await _storageService.loadNotes();
      if (notesData.isEmpty) {
        await _loadSampleData();
      } else {
        _notes.clear();
        _notes.addAll(notesData.map((data) => Note.fromJson(data)));
      }
    } catch (e) {
      debugPrint('Error initializing notes: $e');
      await _loadSampleData();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadSampleData() async {
    final now = DateTime.now();
    final sampleNotes = [
      Note(
        id: const Uuid().v4(),
        title: '📝 Welcome to Jotter',
        content: 'This is your first note! Start writing your thoughts, ideas, and reminders here. You can organize notes with folders, add colors, and mark favorites.',
        color: NoteColors.mint.value,
        isFavorite: true,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Note(
        id: const Uuid().v4(),
        title: '🛒 Shopping List',
        content: '- Fresh vegetables\n- Milk and eggs\n- Bread\n- Coffee beans\n- Fruits',
        color: NoteColors.coral.value,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Note(
        id: const Uuid().v4(),
        title: '💡 Project Ideas',
        content: 'Mobile app concepts:\n1. Habit tracker with streaks\n2. Recipe organizer\n3. Expense manager\n4. Meditation timer',
        color: NoteColors.lavender.value,
        isFavorite: true,
        createdAt: now.subtract(const Duration(hours: 12)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
      Note(
        id: const Uuid().v4(),
        title: '🎯 Goals for 2024',
        content: '- Learn a new language\n- Read 24 books\n- Exercise 3x per week\n- Travel to 3 new places\n- Complete online courses',
        color: NoteColors.amber.value,
        createdAt: now.subtract(const Duration(hours: 6)),
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      Note(
        id: const Uuid().v4(),
        title: '🎵 Music Playlist',
        content: 'Songs to add:\n- Midnight City\n- Electric Feel\n- Do I Wanna Know\n- Take On Me\n- Somebody That I Used To Know',
        color: NoteColors.sky.value,
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
    ];

    _notes.addAll(sampleNotes);
    await _saveToStorage();
  }

  Future<void> _saveToStorage() async {
    await _storageService.saveNotes(_notes.map((n) => n.toJson()).toList());
  }

  Future<void> addNote(Note note) async {
    _notes.insert(0, note);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = note.copyWith(updatedAt: DateTime.now());
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(
        isFavorite: !_notes[index].isFavorite,
        updatedAt: DateTime.now(),
      );
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> toggleArchive(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(
        isArchived: !_notes[index].isArchived,
        updatedAt: DateTime.now(),
      );
      await _saveToStorage();
      notifyListeners();
    }
  }

  List<Note> searchNotes(String query) {
    if (query.isEmpty) return activeNotes;
    final lowerQuery = query.toLowerCase();
    return activeNotes.where((note) =>
      note.title.toLowerCase().contains(lowerQuery) ||
      note.content.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  List<Note> getNotesByFolder(String? folderId) {
    return activeNotes.where((n) => n.folderId == folderId).toList();
  }

  List<Note> getNotesByColor(int color) {
    return activeNotes.where((n) => n.color == color).toList();
  }

  List<Note> sortNotes(List<Note> notes, String sortBy) {
    final sorted = List<Note>.from(notes);
    switch (sortBy) {
      case 'title':
        sorted.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'created':
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'modified':
        sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
    }
    return sorted;
  }
}
