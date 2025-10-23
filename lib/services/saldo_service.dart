import 'package:shared_preferences/shared_preferences.dart';

class SaldoService {
  static const String _keySaldo = 'saldo';

  Future<double> getSaldo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keySaldo) ?? 0.0;
  }

  Future<void> tambahSaldo(double jumlah) async {
    final prefs = await SharedPreferences.getInstance();
    final saldoSekarang = prefs.getDouble(_keySaldo) ?? 0.0;
    await prefs.setDouble(_keySaldo, saldoSekarang + jumlah);
  }

  Future<void> kurangiSaldo(double jumlah) async {
    final prefs = await SharedPreferences.getInstance();
    final saldoSekarang = prefs.getDouble(_keySaldo) ?? 0.0;
    final saldoBaru = saldoSekarang - jumlah;
    await prefs.setDouble(_keySaldo, saldoBaru < 0 ? 0 : saldoBaru);
  }

  Future<void> resetSaldo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySaldo);
  }
}
