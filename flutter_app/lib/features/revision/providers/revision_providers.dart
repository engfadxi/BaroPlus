import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/revision_repository.dart';

final revisionRepositoryProvider = Provider((ref) => RevisionRepository());

final subjectsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.read(revisionRepositoryProvider);
  return repository.getSubjects();
});

final questionsProvider = FutureProvider.family<List<Map<String, dynamic>>, int>((ref, topicId) async {
  final repository = ref.read(revisionRepositoryProvider);
  return repository.getQuestions(topicId);
});
