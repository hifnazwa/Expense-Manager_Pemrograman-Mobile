import 'package:flutter/material.dart';
import '../services/expense_service.dart';
import '../models/expense.dart';
import '../utils/format_helper.dart';
import '../services/saving_service.dart';
import '../services/saldo_service.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final ExpenseService _expenseService = ExpenseService();
  final SaldoService _saldoService = SaldoService();

  @override
  void initState() {
    super.initState();
    _expenseService.loadFromLocal().then((_) => setState(() {}));
  }

  void _showAddExpenseDialog() {
    final categoryC = TextEditingController();
    final amountC = TextEditingController();
    bool isSaving = true; // true = nabung, false = beli buku

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInner) {
          return AlertDialog(
            title: const Text('Tambah Transaksi'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  ChoiceChip(
                    label: const Text('Nabung'),
                    selected: isSaving,
                    onSelected: (_) => setInner(() => isSaving = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Beli Buku'),
                    selected: !isSaving,
                    onSelected: (_) => setInner(() => isSaving = false),
                  ),
                ]),
                const SizedBox(height: 10),
                TextField(
                  controller: categoryC,
                  decoration: InputDecoration(
                    labelText: isSaving ? 'Catatan (opsional)' : 'Judul Buku',
                  ),
                ),
                TextField(
                  controller: amountC,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final category = categoryC.text.trim().isEmpty
                      ? (isSaving ? 'Nabung' : 'Pembelian Buku')
                      : categoryC.text.trim();
                  final amount = double.tryParse(amountC.text) ?? 0;
                  if (amount <= 0) return;

                  if (isSaving) {
                    // NABUNG: ambil dari saldo utama
                    double saldo = await _saldoService.getSaldo();
                    if (saldo < amount) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Saldo utama tidak cukup 😢')),
                      );
                      return;
                    }

                    await _saldoService.kurangiSaldo(amount);
                    await SavingService.addSaving(amount,
                        deskripsi: "Nabung - $category");
                  } else {
                    // BELI BUKU: ambil dari tabungan dulu
                    double tabungan = await SavingService.getSaving();
                    double saldo = await _saldoService.getSaldo();

                    if (tabungan >= amount) {
                      // cukup di tabungan
                      await SavingService.withdrawSaving(amount,
                          deskripsi: "Beli Buku - $category");
                    } else if (tabungan + saldo >= amount) {
                      // tabungan kurang → ambil sisanya dari saldo utama
                      double sisa = amount - tabungan;
                      await SavingService.withdrawSaving(tabungan,
                          deskripsi: "Beli Buku - $category (pakai tabungan)");
                      await _saldoService.kurangiSaldo(sisa);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text("Tabungan & saldo tidak cukup 😢")),
                      );
                      return;
                    }
                  }

                  // Simpan transaksi ke riwayat pengeluaran
                  await _expenseService.addExpense(
                    Expense(
                      category: category,
                      amount: amount.toInt(),
                      date: DateTime.now(),
                    ),
                  );

                  setState(() {});
                  if (context.mounted) Navigator.pop(ctx);
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenses = _expenseService.getAllExpenses().reversed.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengeluaran & Tabungan')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddExpenseDialog,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Transaksi',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    formatCurrency(
                        _expenseService.getAllExpenses().fold<int>(
                            0, (sum, e) => sum + e.amount)),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: expenses.isEmpty
                ? const Center(
                child: Text('Belum ada transaksi. Tekan + untuk menambah.'))
                : ListView.builder(
              itemCount: expenses.length,
              itemBuilder: (context, i) {
                final e = expenses[i];
                return ListTile(
                  leading: Icon(
                    e.category.toLowerCase().contains('buku')
                        ? Icons.book
                        : Icons.savings,
                    color: e.category.toLowerCase().contains('buku')
                        ? Colors.redAccent
                        : Colors.green,
                  ),
                  title: Text(e.category),
                  subtitle:
                  Text(e.date.toLocal().toString().split(' ')[0]),
                  trailing: Text(formatCurrency(e.amount)),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
