import 'package:ask_jimmy/core/data/database/app_database.dart';

class BooksOperations {
  final AppDatabase db;

  BooksOperations({required this.db} );

  Future<int> createBook(BooksCompanion book) {
    return db.into(db.books).insert(book);
  }

  Future<List<Book>> getAllBooks() {
    return db.select(db.books).get();
  }

  Future<Book?> getBook(String id) {
    return (db.select(
      db.books,
    )..where((book) => book.id.equals(id))).getSingleOrNull();
  }

  Future<int> updateBook(BooksCompanion book) {
    return (db.update(
      db.books,
    )..where((b) => b.id.equals(book.id.value))).write(book);
  }

  Future<int> deleteBok(String id) {
    return (db.delete(db.books)..where((book) => book.id.equals(id))).go();
  }
}
