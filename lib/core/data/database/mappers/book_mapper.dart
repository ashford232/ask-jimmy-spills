import 'package:ask_jimmy/core/data/database/app_database.dart';
import 'package:ask_jimmy/app/features/books/logic/models/book_model.dart';
import 'package:drift/drift.dart';

extension BookModelMapper on BookModel {
  BooksCompanion toCompanion() {
    return BooksCompanion.insert(
      id: id,
      uid: uid,
      title: title,
      subtitle: Value(subtitle),
      synopsis: Value(synopsis),
      cover: Value(cover),
      primaryGenre: Value(primaryGenre),
      genres: genres,
      tags: tags,
      ageRating: Value(ageRating),
      status: Value(status.name.toLowerCase()),
      contentWarnings: contentWarnings,
      language: language,
      createdAt: createdAt,
      updatedAt: updatedAt,
      publishedAt: Value(publishedAt),
    );
  }
}

extension BookMapper on Book {
  BookModel toModel() {
    return BookModel(
      id: id,
      uid: uid,
      title: title,
      subtitle: subtitle,
      synopsis: synopsis,
      cover: cover,
      primaryGenre: primaryGenre,
      ageRating: ageRating,
      language: language,
      status: getWorkStatus(status),
      createdAt: createdAt,
      updatedAt: updatedAt,
      publishedAt: publishedAt,
      contentWarnings: contentWarnings,
      genres: genres,
      tags: tags,
    );
  }
}
