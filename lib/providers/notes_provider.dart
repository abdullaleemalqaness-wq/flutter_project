import 'package:flutter/material.dart';
import '../database/notes_db.dart';
import '../models/secure_note.dart';

class NotesProvider with ChangeNotifier {
  final NotesDatabase _database = NotesDatabase.instance;
  List<SecureNote> _notes = [];
  bool _isLoading = false;

  List<SecureNote> get notes => _notes;
  bool get isLoading => _isLoading;

  Future<void> loadNotes() async {
    _isLoading = true;
    notifyListeners();

    try {
      _notes = await _database.getAllNotes();
    } catch (e) {
      debugPrint('Error loading notes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addNote(SecureNote note) async {
    try {
      await _database.insertNote(note);
      await loadNotes();
      return true;
    } catch (e) {
      debugPrint('Error adding note: $e');
      return false;
    }
  }

  Future<bool> updateNote(SecureNote note) async {
    try {
      await _database.updateNote(note);
      await loadNotes();
      return true;
    } catch (e) {
      debugPrint('Error updating note: $e');
      return false;
    }
  }

  Future<bool> deleteNote(int id) async {
    try {
      await _database.deleteNote(id);
      await loadNotes();
      return true;
    } catch (e) {
      debugPrint('Error deleting note: $e');
      return false;
    }
  }

  Future<List<SecureNote>> searchNotes(String query) async {
    try {
      return await _database.searchNotes(query);
    } catch (e) {
      debugPrint('Error searching notes: $e');
      return [];
    }
  }

  Future<SecureNote?> getNoteById(int id) async {
    try {
      return await _database.getNoteById(id);
    } catch (e) {
      debugPrint('Error getting note: $e');
      return null;
    }
  }
}
