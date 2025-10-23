class Expense {
  final String category; // misal: "Nabung" atau judul buku saat pembelian
  final int amount;
  final DateTime date;

  Expense({
    required this.category,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'category': category,
    'amount': amount,
    'date': date.toIso8601String(),
  };

  factory Expense.fromMap(Map<String, dynamic> m) => Expense(
    category: m['category'],
    amount: m['amount'],
    date: DateTime.parse(m['date']),
  );
}
