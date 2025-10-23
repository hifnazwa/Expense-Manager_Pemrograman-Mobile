import 'package:flutter/material.dart';
import '../services/book_service.dart';
import '../models/book.dart';

class BookListScreen extends StatefulWidget {
  const BookListScreen({super.key});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  final BookService _bookService = BookService();

  @override
  Widget build(BuildContext context) {
    final books = _bookService.getBooks();

    return Scaffold(
      appBar: AppBar(title: const Text("Koleksi Bukuku 📚")),
      backgroundColor: Theme.of(context).colorScheme.background,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddBookDialog,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: books.length,
        itemBuilder: (context, index) {
          final book = books[index];
          return _buildBookCard(book, index);
        },
      ),
    );
  }

  Widget _buildBookCard(Book book, int index) {
    final progress = (book.totalPage <= 0) ? 0.0 : (book.currentPage / book.totalPage).clamp(0.0, 1.0);

    Color statusColor;
    IconData icon;
    switch (book.status) {
      case 'selesai':
        statusColor = Colors.green.shade400;
        icon = Icons.check_circle;
        break;
      case 'baca':
        statusColor = Colors.amber.shade600;
        icon = Icons.menu_book_rounded;
        break;
      default:
        statusColor = Colors.grey;
        icon = Icons.new_releases_rounded;
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(child: Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), overflow: TextOverflow.ellipsis)),
            Row(children: [Icon(icon, color: statusColor), const SizedBox(width: 6), Text(book.status, style: TextStyle(color: statusColor, fontWeight: FontWeight.w600))])
          ]),
          const SizedBox(height: 6),
          Text(book.author, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 10),
          if (book.status == 'baca') ...[
            LinearProgressIndicator(value: progress, color: Colors.amber.shade600, backgroundColor: Colors.grey.shade300, minHeight: 6),
            const SizedBox(height: 6),
            Text("Halaman ${book.currentPage} dari ${book.totalPage} (${(progress * 100).toStringAsFixed(0)}%)"),
            const SizedBox(height: 8),
            Row(children: [
              ElevatedButton.icon(
                onPressed: () => _updateProgressDialog(index, book),
                icon: const Icon(Icons.update),
                label: const Text("Update Halaman"),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    book.status = 'selesai';
                    book.currentPage = book.totalPage;
                  });
                },
                child: const Text('Mark as Finished'),
              )
            ])
          ] else if (book.status == 'selesai') ...[
            const Text("Sudah selesai dibaca 🎉", style: TextStyle(fontStyle: FontStyle.italic))
          ] else ...[
            const Text("Belum mulai dibaca 🕮", style: TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  book.status = 'baca';
                  book.currentPage = 1;
                });
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Mulai Baca'),
            )
          ]
        ]),
      ),
    );
  }

  void _showAddBookDialog() {
    final titleC = TextEditingController();
    final authorC = TextEditingController();
    final priceC = TextEditingController();
    final totalPageC = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Buku Baru'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: titleC, decoration: const InputDecoration(labelText: 'Judul')),
              TextField(controller: authorC, decoration: const InputDecoration(labelText: 'Penulis')),
              TextField(controller: priceC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga (opsional)')),
              TextField(controller: totalPageC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Halaman')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final title = titleC.text.trim();
              if (title.isEmpty) return;
              final author = authorC.text.trim().isEmpty ? '-' : authorC.text.trim();
              final price = int.tryParse(priceC.text) ?? 0;
              final totalPage = int.tryParse(totalPageC.text) ?? 100;
              final book = Book(title: title, author: author, price: price, totalPage: totalPage, status: 'baru');
              setState(() => BookService().addBook(book));
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          )
        ],
      ),
    );
  }

  void _updateProgressDialog(int index, Book book) {
    final pageC = TextEditingController(text: book.currentPage.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Halaman Terakhir'),
        content: TextField(controller: pageC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Halaman ke-')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final page = int.tryParse(pageC.text) ?? book.currentPage;
              setState(() {
                book.currentPage = page.clamp(0, book.totalPage);
                if (book.currentPage >= book.totalPage) {
                  book.status = 'selesai';
                }
              });
              Navigator.pop(ctx);
            },
            child: const Text('Update'),
          )
        ],
      ),
    );
  }
}
