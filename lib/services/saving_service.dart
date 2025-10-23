import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SavingService {
  static const String _keySaving = 'saving_balance';
  static const String _keyHistory = 'saving_history';

  /// Ambil saldo tabungan
  static Future<double> getSaving() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_keySaving);
    return saved != null ? double.tryParse(saved) ?? 0.0 : 0.0;
  }

  /// Tambah tabungan
  static Future<void> addSaving(double amount, {String? deskripsi}) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getSaving();
    final newBalance = current + amount;
    await prefs.setString(_keySaving, newBalance.toString());

    List<String> history = prefs.getStringList(_keyHistory) ?? [];
    final record = jsonEncode({
      'tipe': 'tambah',
      'jumlah': amount,
      'tanggal': DateTime.now().toIso8601String(),
      'deskripsi': deskripsi ?? 'Tambah tabungan',
    });
    history.insert(0, record);
    await prefs.setStringList(_keyHistory, history);
  }

  /// Kurangi tabungan (beli wishlist)
  static Future<void> withdrawSaving(double amount, {String? deskripsi}) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getSaving();
    final newBalance = (current - amount).clamp(0.0, double.infinity);
    await prefs.setString(_keySaving, newBalance.toString());

    List<String> history = prefs.getStringList(_keyHistory) ?? [];
    final record = jsonEncode({
      'tipe': 'kurang',
      'jumlah': amount,
      'tanggal': DateTime.now().toIso8601String(),
      'deskripsi': deskripsi ?? 'Pengeluaran tabungan',
    });
    history.insert(0, record);
    await prefs.setStringList(_keyHistory, history);
  }

  /// Ambil seluruh riwayat tabungan
  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_keyHistory) ?? [];
    return history.map((e) => Map<String, dynamic>.from(jsonDecode(e))).toList();
  }

  static Future<void> resetSaving() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySaving);
    await prefs.remove(_keyHistory);
  }
}
