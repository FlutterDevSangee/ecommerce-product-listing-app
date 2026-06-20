import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  static const String cartKey = 'cart';
  final Map<int, CartItemModel> _items = {};
  Map<int, CartItemModel> get items => _items;
  List<CartItemModel> get cartItems => _items.values.toList();
  int get itemCount => _items.length;

  double get totalAmount {
    double total = 0;
    for (final item in _items.values) {
      total += item.price * item.quantity;
    }
    return total;
  }

  /// Add Product
  Future<void> addToCart(ProductModel product) async {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity++;
    } else {
      _items[product.id] = CartItemModel(
        id: product.id,
        title: product.title,
        price: product.price,
        quantity: 1,
      );
    }
    await saveCart();
    notifyListeners();
  }

  /// Increase Quantity
  Future<void> incrementQuantity(int productId) async {
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity++;
      await saveCart();
      notifyListeners();
    }
  }

  /// Decrease Quantity
  Future<void> decrementQuantity(int productId) async {
    if (!_items.containsKey(productId)) return;
    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity--;
    } else {
      _items.remove(productId);
    }
    await saveCart();
    notifyListeners();
  }

  /// Remove Item
  Future<void> removeItem(int productId) async {
    _items.remove(productId);
    await saveCart();
    notifyListeners();
  }

  /// Clear Cart
  Future<void> clearCart() async {
    _items.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cartKey);
    notifyListeners();
  }

  /// Save Cart
  Future<void> saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = _items.values.map((item) => item.toJson()).toList();
    await prefs.setString(cartKey, jsonEncode(cartData));
  }

  /// Load Cart
  Future<void> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartString = prefs.getString(cartKey);
      if (cartString == null) return;
      final List<dynamic> decoded = jsonDecode(cartString);
      _items.clear();
      for (var item in decoded) {
        final cartItem = CartItemModel.fromJson(item);
        _items[cartItem.id] = cartItem;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading cart: $e');
    }
  }
}
