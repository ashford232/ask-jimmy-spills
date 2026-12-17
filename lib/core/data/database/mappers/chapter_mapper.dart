import 'package:ask_jimmy/core/data/database/app_database.dart';
import 'package:ask_jimmy/app/features/books/logic/models/book_model.dart';
import 'package:ask_jimmy/app/features/books/logic/models/chapter_model.dart';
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

extension ChapterMapper on Chapter {
  ChapterModel toModel() {
    return ChapterModel(
      id: id,
      bookId: bookId,
      title: title,
      content: content,
      position: position,
      status: getWorkStatus(status),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
