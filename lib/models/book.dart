class Book {
  String title;
  String author;
  int price;
  String status; // "baru", "baca", "selesai"
  int currentPage;
  int totalPage;

  Book({
    required this.title,
    required this.author,
    required this.price,
    this.status = "baru",
    this.currentPage = 0,
    this.totalPage = 100,
  });

  // serialisasi minimal (opsional untuk penyimpanan)
  Map<String, dynamic> toMap() => {
    'title': title,
    'author': author,
    'price': price,
    'status': status,
    'currentPage': currentPage,
    'totalPage': totalPage,
  };

  factory Book.fromMap(Map<String, dynamic> m) => Book(
    title: m['title'],
    author: m['author'],
    price: m['price'],
    status: m['status'],
    currentPage: m['currentPage'],
    totalPage: m['totalPage'],
  );
}
