import '../models/book.dart';

class BookService {
  BookService._privateConstructor();
  static final BookService _instance = BookService._privateConstructor();
  factory BookService() => _instance;

  final List<Book> _books = [
    Book(title: "The Psychology of Money", author: "Morgan Housel", price: 90000, status: "selesai", currentPage: 250, totalPage: 250),
    Book(title: "Atomic Habits", author: "James Clear", price: 150000, status: "baca", currentPage: 75, totalPage: 300),
    Book(title: "Ikigai", author: "Héctor García", price: 120000, status: "baru"),
  ];

  List<Book> getBooks() => List.unmodifiable(_books);

  void addBook(Book book) {
    _books.add(book);
  }

  void updateBook(int index, Book book) {
    _books[index] = book;
  }
}
