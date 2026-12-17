import 'package:ask_jimmy/app/features/books/logic/models/chapter_model.dart';
import 'package:ask_jimmy/core/data/database/mappers/chapter_mapper.dart';
import 'package:ask_jimmy/core/data/database/operations/chapters_operations.dart';
import 'package:ask_jimmy/core/providers/database_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chaptersOperationsProvider = Provider<ChaptersOperations>((ref) {
  final db = ref.watch(databaseProvider);

  return ChaptersOperations(db: db);
});

final chaptersProvider = FutureProvider.family<List<ChapterModel>, String>((
  ref,
  bookId,
) async {
  final operations = ref.watch(chaptersOperationsProvider);

  final chapters = await operations.getBookChapters(bookId);

  return chapters.map((chapter) => chapter.toModel()).toList();
});
