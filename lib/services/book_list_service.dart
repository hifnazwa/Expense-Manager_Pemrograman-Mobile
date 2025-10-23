import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

class BookListService {
  static const _bookListKey = 'book_list';

  Future<List<Book>> getBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_bookListKey);
    if (jsonString == null) return [];

    final List decoded = json.decode(jsonString);
    return decoded.map((b) => Book.fromMap(b)).toList();
  }

  Future<void> addBook(Book book) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getBooks();
    list.add(book);

    final encoded = json.encode(list.map((b) => b.toMap()).toList());
    await prefs.setString(_bookListKey, encoded);
  }
}
