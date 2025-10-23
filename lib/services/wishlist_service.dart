import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wishlist.dart';

class WishlistService {
  static const _wishlistKey = 'wishlist_items';

  Future<List<WishlistItem>> getWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_wishlistKey);
    if (jsonString == null) return [];

    final List decoded = json.decode(jsonString);
    return decoded.map((m) => WishlistItem.fromMap(m)).toList();
  }

  Future<void> addWishlistItem(WishlistItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getWishlist();
    list.add(item);

    final encoded = json.encode(list.map((e) => e.toMap()).toList());
    await prefs.setString(_wishlistKey, encoded);
  }

  Future<void> removeWishlistItem(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getWishlist();
    if (index < list.length) {
      list.removeAt(index);
      final encoded = json.encode(list.map((e) => e.toMap()).toList());
      await prefs.setString(_wishlistKey, encoded);
    }
  }

  Future<void> removeWishlistItemByTitle(String title) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getWishlist();
    list.removeWhere((item) => item.title == title);
    final encoded = json.encode(list.map((e) => e.toMap()).toList());
    await prefs.setString(_wishlistKey, encoded);
  }

  double getProgress(WishlistItem item) {
    final saved = item.price;
    if (saved <= 0) return 0.0;
    return 0.0; // kamu bisa ganti kalau mau ada progress saving
  }
}
