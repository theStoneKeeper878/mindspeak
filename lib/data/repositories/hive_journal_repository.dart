import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/journal_entry.dart';
import '../../domain/repositories/journal_repository.dart';

class HiveJournalRepository implements JournalRepository {
  Box<JournalEntry> get _box => Hive.box<JournalEntry>(AppConstants.hiveJournalBox);

  @override
  Future<List<JournalEntry>> getAll() async {
    final entries = _box.values.toList();
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  @override
  Future<void> save(JournalEntry entry) async {
    await _box.put(entry.id, entry);
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  @override
  Future<void> clearAll() async {
    await _box.clear();
  }

  @override
  Future<List<JournalEntry>> filterByEmotion(String emotion) async {
    final all = await getAll();
    if (emotion == 'all') return all;
    return all.where((e) => e.primaryEmotion == emotion).toList();
  }

  @override
  Stream<List<JournalEntry>> watchAll() {
    return _box.watch().map((_) {
      final entries = _box.values.toList();
      entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return entries;
    });
  }
}
