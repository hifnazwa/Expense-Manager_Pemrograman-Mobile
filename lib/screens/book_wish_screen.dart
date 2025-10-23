import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/wishlist_service.dart';
import '../services/saving_service.dart';
import '../utils/format_helper.dart';
import '../models/wishlist.dart';

class BookWishScreen extends StatefulWidget {
  const BookWishScreen({super.key});

  @override
  State<BookWishScreen> createState() => _BookWishScreenState();
}

class _BookWishScreenState extends State<BookWishScreen> {
  final WishlistService _wishlistService = WishlistService();
  double _savingBalance = 0.0;

  @override
  void initState() {
    super.initState();
    _loadSavings();
  }

  Future<void> _loadSavings() async {
    final balance = await SavingService.getSaving();
    setState(() {
      _savingBalance = balance;
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Book Wishlist 💰')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddWishlistDialog,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tabungan Wishlist Saat Ini',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(
                        formatCurrency(_savingBalance),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ]),
                ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.pushNamed(context, '/saldo');
                    _loadSavings(); // refresh setelah kembali
                  },
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  label: const Text('Lihat Saldo'),
                )
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ✅ FutureBuilder untuk menunggu data wishlist
          Expanded(
            child: FutureBuilder<List<WishlistItem>>(
              future: _wishlistService.getWishlist(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                      child: Text('Terjadi kesalahan: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Belum ada wishlist buku 📚'));
                }

                final wishlist = snapshot.data!;
                return ListView.builder(
                  itemCount: wishlist.length,
                  itemBuilder: (context, i) {
                    final item = wishlist[i];
                    final canBuy = _savingBalance >= item.price;
                    final progress =
                    (_savingBalance / item.price).clamp(0.0, 1.0);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                        child: Text(item.title,
                                            style: const TextStyle(
                                                fontWeight:
                                                FontWeight.bold))),
                                    Icon(
                                      canBuy
                                          ? Icons.check_circle_rounded
                                          : Icons.savings_rounded,
                                      color: canBuy
                                          ? Colors.green
                                          : Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                    )
                                  ]),
                              const SizedBox(height: 6),
                              Text(item.author,
                                  style:
                                  const TextStyle(color: Colors.grey)),
                              const SizedBox(height: 10),
                              LinearProgressIndicator(
                                value: progress,
                                color: canBuy
                                    ? Colors.green
                                    : Colors.amber.shade600,
                                minHeight: 6,
                                backgroundColor: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                        'Harga: ${formatter.format(item.price)}'),
                                    Text(
                                        'Progress: ${(progress * 100).toStringAsFixed(0)}%')
                                  ]),
                              const SizedBox(height: 6),
                              if (canBuy)
                                Text('✨ Bisa dibeli sekarang!',
                                    style: TextStyle(
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.w600))
                              else
                                Text(
                                  'Kurang ${formatter.format(item.price - _savingBalance)} lagi',
                                  style: const TextStyle(
                                      fontStyle: FontStyle.italic),
                                ),
                              const SizedBox(height: 8),
                              Row(children: [
                                TextButton(
                                  onPressed: () =>
                                      _showEditWishlistDialog(i, item),
                                  child: const Text('Edit'),
                                ),
                                const SizedBox(width: 8),
                                TextButton(
                                  onPressed: () async {
                                    await _wishlistService
                                        .removeWishlistItem(i);
                                    setState(() {});
                                  },
                                  child: const Text('Hapus',
                                      style:
                                      TextStyle(color: Colors.red)),
                                ),
                              ])
                            ]),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      ),
    );
  }

  void _showAddWishlistDialog() {
    final titleC = TextEditingController();
    final authorC = TextEditingController();
    final priceC = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah ke Wishlist'),
        content:
        Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: titleC,
              decoration:
              const InputDecoration(labelText: 'Judul')),
          TextField(
              controller: authorC,
              decoration:
              const InputDecoration(labelText: 'Penulis')),
          TextField(
              controller: priceC,
              decoration:
              const InputDecoration(labelText: 'Harga'),
              keyboardType: TextInputType.number),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final title = titleC.text.trim();
              if (title.isEmpty) return;
              final author = authorC.text.trim().isEmpty
                  ? '-'
                  : authorC.text.trim();
              final price = int.tryParse(priceC.text) ?? 0;

              await _wishlistService.addWishlistItem(WishlistItem(
                  title: title, author: author, price: price));

              if (mounted) setState(() {});
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          )
        ],
      ),
    );
  }

  void _showEditWishlistDialog(int index, WishlistItem item) {
    final titleC = TextEditingController(text: item.title);
    final authorC = TextEditingController(text: item.author);
    final priceC = TextEditingController(text: item.price.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Wishlist'),
        content:
        Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: titleC,
              decoration:
              const InputDecoration(labelText: 'Judul')),
          TextField(
              controller: authorC,
              decoration:
              const InputDecoration(labelText: 'Penulis')),
          TextField(
              controller: priceC,
              decoration:
              const InputDecoration(labelText: 'Harga'),
              keyboardType: TextInputType.number),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final title = titleC.text.trim();
              final author = authorC.text.trim();
              final price = int.tryParse(priceC.text) ?? item.price;
              final newItem = WishlistItem(
                  title: title, author: author, price: price);

              await _wishlistService.removeWishlistItem(index);
              await _wishlistService.addWishlistItem(newItem);

              if (mounted) setState(() {});
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          )
        ],
      ),
    );
  }
}
