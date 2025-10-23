class WishlistItem {
  String title;
  String author;
  int price;

  WishlistItem({
    required this.title,
    required this.author,
    required this.price,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'author': author,
    'price': price,
  };

  factory WishlistItem.fromMap(Map<String, dynamic> m) => WishlistItem(
    title: m['title'],
    author: m['author'],
    price: m['price'],
  );
}
