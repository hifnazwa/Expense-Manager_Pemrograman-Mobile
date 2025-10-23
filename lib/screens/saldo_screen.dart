import 'package:flutter/material.dart';
import '../services/saldo_service.dart';
import '../services/saving_service.dart';
import '../utils/format_helper.dart';

class SaldoScreen extends StatefulWidget {
  const SaldoScreen({super.key});

  @override
  State<SaldoScreen> createState() => _SaldoScreenState();
}

class _SaldoScreenState extends State<SaldoScreen> {
  final SaldoService _saldoService = SaldoService();
  double _saldo = 0;
  double _saving = 0;
  List<Map<String, dynamic>> _history = [];

  final TextEditingController _tabungController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final s = await _saldoService.getSaldo();
    final tab = await SavingService.getSaving();
    final h = await SavingService.getHistory();
    setState(() {
      _saldo = s;
      _saving = tab;
      _history = h;
    });
  }

  Future<void> _tambahTabungan() async {
    if (_tabungController.text.isEmpty) return;
    double jumlah = double.tryParse(_tabungController.text) ?? 0;
    if (jumlah <= 0) return;

    // kurangi saldo utama
    await _saldoService.kurangiSaldo(jumlah);
    // tambah ke tabungan
    await SavingService.addSaving(jumlah, deskripsi: "Top-up Tabungan dari Saldo");
    _tabungController.clear();
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saldo & Tabungan')),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: const Color(0xFFD9ED92),
              elevation: 4,
              shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Saldo Utama",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(formatCurrency(_saldo.toInt()),
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF386641))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFFA7C957),
              elevation: 4,
              shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Tabungan Wishlist",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(formatCurrency(_saving.toInt()),
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF283618))),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _tabungController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Tambah ke tabungan',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _tambahTabungan,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF386641),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
                          ),
                          child: const Text("Tambah"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text("Riwayat Tabungan",
                style:
                TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 8),
            if (_history.isEmpty)
              const Center(child: Text("Belum ada riwayat tabungan"))
            else
              ..._history.map((e) => ListTile(
                leading: Icon(
                  e['tipe'] == 'tambah'
                      ? Icons.add_circle_outline
                      : Icons.remove_circle_outline,
                  color: e['tipe'] == 'tambah'
                      ? Colors.green
                      : Colors.redAccent,
                ),
                title: Text(e['deskripsi']),
                subtitle:
                Text(e['tanggal'].toString().split('T')[0]),
                trailing: Text(formatCurrency(e['jumlah'].toInt())),
              )),
          ],
        ),
      ),
    );
  }
}
