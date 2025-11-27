import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  static const String _notesKey = 'notes';
  static const String _foldersKey = 'folders';
  static const String _userKey = 'user';

  Future<void> saveNotes(List<Map<String, dynamic>> notes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_notesKey, jsonEncode(notes));
    } catch (e) {
      debugPrint('Error saving notes: $e');
    }
  }

  Future<List<Map<String, dynamic>>> loadNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = prefs.getString(_notesKey);
      if (notesJson == null) return [];
      
      final decoded = jsonDecode(notesJson) as List;
      final validNotes = <Map<String, dynamic>>[];
      
      for (var item in decoded) {
        if (item is Map<String, dynamic> && item.containsKey('id') && item.containsKey('title')) {
          validNotes.add(item);
        } else {
          debugPrint('Skipping invalid note entry: $item');
        }
      }
      
      if (validNotes.length != decoded.length) {
        await saveNotes(validNotes);
      }
      
      return validNotes;
    } catch (e) {
      debugPrint('Error loading notes: $e');
      return [];
    }
  }

  Future<void> saveFolders(List<Map<String, dynamic>> folders) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_foldersKey, jsonEncode(folders));
    } catch (e) {
      debugPrint('Error saving folders: $e');
    }
  }

  Future<List<Map<String, dynamic>>> loadFolders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final foldersJson = prefs.getString(_foldersKey);
      if (foldersJson == null) return [];
      
      final decoded = jsonDecode(foldersJson) as List;
      final validFolders = <Map<String, dynamic>>[];
      
      for (var item in decoded) {
        if (item is Map<String, dynamic> && item.containsKey('id') && item.containsKey('name')) {
          validFolders.add(item);
        } else {
          debugPrint('Skipping invalid folder entry: $item');
        }
      }
      
      if (validFolders.length != decoded.length) {
        await saveFolders(validFolders);
      }
      
      return validFolders;
    } catch (e) {
      debugPrint('Error loading folders: $e');
      return [];
    }
  }

  Future<void> saveUser(Map<String, dynamic> user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user));
    } catch (e) {
      debugPrint('Error saving user: $e');
    }
  }

  Future<Map<String, dynamic>?> loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      if (userJson == null) return null;
      return jsonDecode(userJson) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Error loading user: $e');
      return null;
    }
  }

  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      debugPrint('Error clearing storage: $e');
    }
  }
}
