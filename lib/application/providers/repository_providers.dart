import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/claude_nlp_repository.dart';
import '../../data/repositories/hive_journal_repository.dart';
import '../../domain/repositories/journal_repository.dart';
import '../../domain/repositories/nlp_repository.dart';

// ── Repository providers ─────────────────────────────────────────────────────

final nlpRepositoryProvider = Provider<NlpRepository>((ref) {
  return ClaudeNlpRepository();
});

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return HiveJournalRepository();
});
