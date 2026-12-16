import 'package:ask_jimmy/app/data/database/app_database.dart';
import 'package:ask_jimmy/app/data/models/book_model.dart';
import 'package:ask_jimmy/app/data/models/chapter_model.dart';
import 'package:drift/drift.dart';

extension ChapterModelMapper on ChapterModel {
  ChaptersCompanion toCompanion() {
    return ChaptersCompanion.insert(
      id: id,
      bookId: bookId,
      title: title,
      content: Value(content),
      status: Value(status.name),
      position: position,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension ChapterMapper on ChaptersCompanion {
  ChapterModel toChapterModel() {
    return ChapterModel(
      id: id.value,
      bookId: bookId.value,
      title: title.value,
      content: content.value,
      position: position.value,
      status: getWorkStatus(status.value),
      createdAt: createdAt.value,
      updatedAt: updatedAt.value,
    );
  }
}
