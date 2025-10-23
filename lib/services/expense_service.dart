import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

class ExpenseService {
  ExpenseService._privateConstructor();
  static final ExpenseService _instance = ExpenseService._privateConstructor();
  factory ExpenseService() => _instance;

  final List<Expense> _expenses = [];
  int _mainBalance = 0;

  List<Expense> getAllExpenses() => List.unmodifiable(_expenses);
  int getMainBalance() => _mainBalance;

  Future<void> addExpense(Expense e) async {
    _expenses.add(e);
    if (e.category.toLowerCase() == 'nabung') {
      _mainBalance += e.amount;
    } else {
      _mainBalance -= e.amount;
    }
    await _saveToLocal();
  }

  Future<void> updateMainBalance(int newBalance) async {
    _mainBalance = newBalance;
    await _saveToLocal();
  }

  int getTotalSavings() {
    int total = 0;
    for (var e in _expenses) {
      if (e.category.toLowerCase() == 'nabung') {
        total += e.amount;
      }
    }
    return total;
  }

  Future<void> _saveToLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final expenseData = _expenses.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList('expenses', expenseData);
    await prefs.setInt('main_balance', _mainBalance);
  }

  Future<void> loadFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('expenses') ?? [];
    _mainBalance = prefs.getInt('main_balance') ?? 0;

    _expenses
      ..clear()
      ..addAll(
        data.map((s) {
          final map = jsonDecode(s) as Map<String, dynamic>;
          return Expense.fromMap(map);
        }).toList(),
      );
  }

  Future<void> updateSavings(String category, int amount) async {
    // buat menambah saldo tabungan tanpa menambah expense baru
    if (category.toLowerCase() == 'nabung') {
      _mainBalance += amount;
    } else {
      _mainBalance -= amount;
    }
    await _saveToLocal();
  }

  Future<void> clearAll() async {
    _expenses.clear();
    _mainBalance = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('expenses');
    await prefs.remove('main_balance');
  }
}
