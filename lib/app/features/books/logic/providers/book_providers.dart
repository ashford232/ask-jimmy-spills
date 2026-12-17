
import 'package:ask_jimmy/app/features/books/logic/models/book_model.dart';
import 'package:ask_jimmy/core/data/database/mappers/book_mapper.dart';
import 'package:ask_jimmy/core/data/database/operations/books_operations.dart';
import 'package:ask_jimmy/core/providers/database_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final booksOperationsProvider = Provider<BooksOperations>((ref) {
  final db = ref.watch(databaseProvider);

  return BooksOperations( db: db);
});


final booksProvider = FutureProvider<List<BookModel>>((ref) async {
  final operations = ref.watch(booksOperationsProvider);

  final books = await operations.getAllBooks();

  return books.map((book) => book.toModel()).toList();
});