import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/book_list_screen.dart';
import 'screens/book_wish_screen.dart';
import 'screens/expense_screen.dart';
import 'utils/constants.dart';
import 'screens/saldo_screen.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book Journey 🍀',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: appColorScheme,
        appBarTheme: AppBarTheme(
          backgroundColor: appColorScheme.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: appColorScheme.primary,
          foregroundColor: Colors.white,
        ),
      ),
      // halaman awal: login
      home: const LoginScreen(),
      routes: {
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/books': (context) => const BookListScreen(),
        '/wishlist': (context) => const BookWishScreen(),
        '/expense': (context) => const ExpenseScreen(),
        '/saldo': (context) => const SaldoScreen(),
      },
    );
  }
}
