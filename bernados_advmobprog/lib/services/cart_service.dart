import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/cart.dart';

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
    try {
      final response = await _client.get(Uri.parse('https://dummyjson.com/carts/user/$userId'));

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
}
