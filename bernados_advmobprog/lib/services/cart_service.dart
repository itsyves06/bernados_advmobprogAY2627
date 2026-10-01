import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../models/cart.dart';
import '../models/product.dart';

class CartService {
  final http.Client _client;

  CartService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Cart>> getAllCarts() async {
    try {
      final response = await _client.get(Uri.parse(cartsUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List cartsJson = data['carts'] ?? [];
        return cartsJson.map((json) => Cart.fromJson(json)).toList();
      }
    } on SocketException {
      return [];
    } on http.ClientException {
      return [];
    }

    return [];
  }

  Future<List<Cart>> getCartByUserId(int userId) async {
    List<Cart> carts = [];
    try {
      final response = await _client.get(Uri.parse('https://dummyjson.com/carts/user/$userId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List cartsJson = data['carts'] ?? [];
        carts = cartsJson.map((json) => Cart.fromJson(json)).toList();
      }
    } on SocketException {
    } on http.ClientException {
    }

    final localProducts = await _getLocalProducts(userId);
    if (localProducts.isEmpty) return carts;

    if (carts.isEmpty) {
      return [_buildCart(id: 0, userId: userId, products: localProducts)];
    }

    final products = List<CartProduct>.from(carts.first.products);
    for (final localProduct in localProducts) {
      final existingIndex = products.indexWhere((product) => product.id == localProduct.id);
      if (existingIndex == -1) {
        products.add(localProduct);
      } else {
        final existing = products[existingIndex];
        products[existingIndex] = _withQuantity(
          existing,
          existing.quantity + localProduct.quantity,
        );
      }
    }

    return [
      _buildCart(id: carts.first.id, userId: userId, products: products),
      ...carts.skip(1),
    ];
  }

  Future<bool> addToCart({
    required int userId,
    required Product product,
    int quantity = 1,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'local_cart_$userId';
      final saved = prefs.getString(key);
      final products = saved == null
          ? <CartProduct>[]
          : (jsonDecode(saved) as List<dynamic>)
              .map((item) => CartProduct.fromJson(item as Map<String, dynamic>))
              .toList();
      final index = products.indexWhere((item) => item.id == product.id);

      if (index == -1) {
        products.add(_cartProductFromProduct(product, quantity));
      } else {
        products[index] = _cartProductFromProduct(
          product,
          products[index].quantity + quantity,
        );
      }

      await prefs.setString(
        key,
        jsonEncode(products.map((item) => item.toJson()).toList()),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<CartProduct>> _getLocalProducts(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('local_cart_$userId');
    if (saved == null) return [];

    return (jsonDecode(saved) as List<dynamic>)
        .map((item) => CartProduct.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  CartProduct _cartProductFromProduct(Product product, int quantity) {
    return CartProduct(
      id: product.id,
      title: product.title,
      price: product.price,
      quantity: quantity,
      total: product.price * quantity,
      discountPercentage: product.discountPercentage,
      discountedPrice: product.price * (1 - product.discountPercentage / 100),
      thumbnail: product.thumbnail,
    );
  }

  CartProduct _withQuantity(CartProduct product, int quantity) {
    return CartProduct(
      id: product.id,
      title: product.title,
      price: product.price,
      quantity: quantity,
      total: product.price * quantity,
      discountPercentage: product.discountPercentage,
      discountedPrice: product.discountedPrice,
      thumbnail: product.thumbnail,
    );
  }

  Cart _buildCart({
    required int id,
    required int userId,
    required List<CartProduct> products,
  }) {
    final total = products.fold<double>(
      0,
      (sum, product) => sum + product.price * product.quantity,
    );
    final discountedTotal = products.fold<double>(
      0,
      (sum, product) => sum + product.discountedPrice * product.quantity,
    );

    return Cart(
      id: id,
      products: products,
      total: total,
      discountedTotal: discountedTotal,
      userId: userId,
      totalProducts: products.length,
      totalQuantity: products.fold<int>(0, (sum, product) => sum + product.quantity),
    );
  }
}