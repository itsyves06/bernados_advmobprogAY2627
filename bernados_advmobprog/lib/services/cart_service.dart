import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/cart.dart';

class CartService {
  Future<List<Cart>> getAllCarts() async {
    final response = await http.get(Uri.parse(cartsUrl)); //This is the URL for fetching carts from the dummyjson API.

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body); //This decodes the JSON response from the API into a Map
      final List cartsJson = data['carts'] ?? [];
      return cartsJson.map((json) => Cart.fromJson(json)).toList(); 
    } else {
      throw Exception('Failed to load carts');
    }
  }

  Future<List<Cart>> getCartByUserId(int userId) async {
    final response = await http.get(Uri.parse('https://dummyjson.com/carts/user/$userId')); //This is the URL for fetching carts for a specific user from the dummyjson API.
    
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List cartsJson = data['carts'] ?? [];
      return cartsJson.map((json) => Cart.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load carts for user $userId');
    }
  }
}
