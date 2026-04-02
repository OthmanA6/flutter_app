import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/cart_model.dart';
import '../data/models/product_model.dart';

class CartProvider with ChangeNotifier {
  Map<int, CartModel> _items = {};

  Map<int, CartModel> get items => {..._items};
  int get itemCount => _items.length;

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.product.price * cartItem.quantity;
    });
    return total;
  }

  CartProvider() {
    loadCartData();
  }

  void addItem(ProductModel product) {
    if (_items.containsKey(product.id)) {
      _items.update(
        product.id,
        (existingItem) => CartModel(
          product: existingItem.product,
          quantity: existingItem.quantity + 1,
        ),
      );
    } else {
      _items.putIfAbsent(
        product.id,
        () => CartModel(product: product, quantity: 1),
      );
    }
    _saveCartData();
    notifyListeners();
  }

  void removeSingleItem(int productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
        (existingItem) => CartModel(
          product: existingItem.product,
          quantity: existingItem.quantity - 1,
        ),
      );
    } else {
      _items.remove(productId);
    }
    _saveCartData();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _saveCartData();
    notifyListeners();
  }

  Future<void> _saveCartData() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> stringKeyedMap = _items.map(
      (key, value) => MapEntry(key.toString(), value.toJson()),
    );
    await prefs.setString('cartData', jsonEncode(stringKeyedMap));
  }

  Future<void> loadCartData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartString = prefs.getString('cartData');

    if (cartString != null) {
      final Map<String, dynamic> decodedData = jsonDecode(cartString);
      _items = decodedData.map(
        (key, value) => MapEntry(int.parse(key), CartModel.fromJson(value)),
      );
      notifyListeners();
    }
  }
}
