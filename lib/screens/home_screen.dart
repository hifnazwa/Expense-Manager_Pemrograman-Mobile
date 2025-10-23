import 'package:flutter/material.dart';
import '../services/saldo_service.dart';
import '../utils/format_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SaldoService _saldoService = SaldoService();
  double _saldo = 0.0;
  final TextEditingController _saldoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSaldo();
  }

  Future<void> _loadSaldo() async {
    double s = await _saldoService.getSaldo();
    setState(() {
      _saldo = s;
    });
  }

  Future<void> _tambahSaldo() async {
    if (_saldoController.text.isEmpty) return;
    double jumlah = double.tryParse(_saldoController.text) ?? 0;
    if (jumlah <= 0) return;

    await _saldoService.tambahSaldo(jumlah);
    _saldoController.clear();
    await _loadSaldo();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saldo berhasil ditambah +${formatCurrency(jumlah.toInt())}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Journey 🍀'),
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF6A994E)),
              child: Text(
                '📚 Book Journey',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.book),
              title: const Text('Daftar Buku'),
              onTap: () => Navigator.pushNamed(context, '/books'),
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Wishlist Buku'),
              onTap: () => Navigator.pushNamed(context, '/wishlist'),
            ),
            ListTile(
              leading: const Icon(Icons.wallet),
              title: const Text('Expense / Pengeluaran'),
              onTap: () => Navigator.pushNamed(context, '/expense'),
            ),
            ListTile(
              leading: const Icon(Icons.savings),
              title: const Text('Saldo & Tabungan'),
              onTap: () => Navigator.pushNamed(context, '/saldo'),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadSaldo,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 🟩 Kartu Saldo utama
              Card(
                color: const Color(0xFFB5E48C),
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Saldo Utama",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formatCurrency(_saldo.toInt()),
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF386641),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios,
                              color: Colors.black54, size: 18),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _saldoController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Tambah saldo',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: _tambahSaldo,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6A994E),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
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

              // 🟨 Dashboard menu
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildDashboardCard(
                      'Daftar Buku', Icons.book, Colors.teal, '/books'),
                  _buildDashboardCard(
                      'Wishlist', Icons.favorite, Colors.pink, '/wishlist'),
                  _buildDashboardCard(
                      'Expense', Icons.wallet, Colors.orange, '/expense'),
                  _buildDashboardCard(
                      'Tentang', Icons.info, Colors.blueGrey, '/about'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard(
      String title, IconData icon, Color color, String route) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
