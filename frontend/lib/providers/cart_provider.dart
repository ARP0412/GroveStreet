import 'package:flutter/foundation.dart';
import '../models/product.dart';
//import 'package:http/http.dart' as http;
//import 'dart:convert';


class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    required this.quantity,
  });

  double get subtotal => product.price * quantity;
}

class CartProvider with ChangeNotifier {
  final Map<int, CartItem> _items = {};

  // Devuelve lista de items 
  List<CartItem> get items => _items.values.toList();

  // Agregar un producto al carrito
  void add(Product p, int qty, {String? size}) {
    if (_items.containsKey(p.id)) {
      _items[p.id]!.quantity += qty;
    } else {
      _items[p.id] = CartItem(product: p, quantity: qty);
    }
    notifyListeners();
  }


  // Eliminar producto por ID
  void remove(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // Vaciar el carrito
  void clear() {
    _items.clear();
    notifyListeners();
  }

  // Total del carrito
  double get total =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  // Actualizar cantidad
  void updateQuantity(int productId, int qty) {
    if (_items.containsKey(productId)) {
      if (qty > 0) {
        _items[productId]!.quantity = qty;
      } else {
        _items.remove(productId);
      }
      notifyListeners();
    }
  }
  // Cantidad total de productos
  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

 
}