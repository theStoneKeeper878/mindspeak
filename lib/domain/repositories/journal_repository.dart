import '../../data/models/journal_entry.dart';

abstract class JournalRepository {
  Future<List<JournalEntry>> getAll();
  Future<void> save(JournalEntry entry);
  Future<void> delete(String id);
  Future<void> clearAll();
  Future<List<JournalEntry>> filterByEmotion(String emotion);
  Stream<List<JournalEntry>> watchAll();
}
