import 'package:ask_jimmy/core/data/database/app_database.dart';
import 'package:drift/drift.dart';

class ChaptersOperations {
  final AppDatabase db;

  ChaptersOperations({required this.db});

  Future<int> createChapter(ChaptersCompanion chapter) {
    return db.into(db.chapters).insert(chapter);
  }

  Future<List<Chapter>> getBookChapters(String bookId) {
    return (db.select(db.chapters)
          ..where((chapter) => chapter.bookId.equals(bookId))
          ..orderBy([(chapter) => OrderingTerm.asc(chapter.position)]))
        .get();
  }

  Future<Chapter?> getChapter(String id) {
    return (db.select(
      db.chapters,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
  }

  Future<int> updateChapter(ChaptersCompanion chapter) {
    return (db.update(
      db.chapters,
    )..where((c) => c.id.equals(chapter.id.value))).write(chapter);
  }

  Future<void> updateChapterPosition({
    required String chapterId,
    required int newPosition,
  }) async {
    await db.transaction(() async {
      final chapter = await getChapter(chapterId);

      if (chapter == null) return;

      final oldPosition = chapter.position;

      if (oldPosition == newPosition) return;

      final bookChapters = await getBookChapters(chapter.bookId);

      if (newPosition < 1 || newPosition > bookChapters.length) {
        throw RangeError('Invalid chapter position');
      }

      if (newPosition < oldPosition) {
        await (db.update(db.chapters)..where(
              (c) =>
                  c.bookId.equals(chapter.bookId) &
                  c.position.isBiggerOrEqualValue(newPosition) &
                  c.position.isSmallerThanValue(oldPosition),
            ))
            .write(
              ChaptersCompanion.custom(
                position: db.chapters.position + const Constant(1),
              ),
            );
      } else {
        await (db.update(db.chapters)..where(
              (c) =>
                  c.bookId.equals(chapter.bookId) &
                  c.position.isBiggerThanValue(oldPosition) &
                  c.position.isSmallerOrEqualValue(newPosition),
            ))
            .write(
              ChaptersCompanion.custom(
                position: db.chapters.position - const Constant(1),
              ),
            );
      }

      await (db.update(
        db.chapters,
      )..where((c) => c.id.equals(chapterId))).write(
        ChaptersCompanion(
          position: Value(newPosition),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }
}
