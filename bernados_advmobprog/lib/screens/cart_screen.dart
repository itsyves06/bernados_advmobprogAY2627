import 'package:bernados_advmobprog/services/cart_service.dart';
import 'package:bernados_advmobprog/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/cart.dart';
import '../widgets/custom_text.dart';
import '../screens/cart_detail_screen.dart';

// This screen displays all the items in the cart for the logged-in user
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<List<Cart>> _cartFuture;
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _cartFuture = _loadUserCart();
  }

  // Refresh cart data when navigating back or updating items
  void _refreshCart() {
    setState(() {
      _cartFuture = _loadUserCart();
    });
  }

  // This function fetches the logged-in user's ID first, then loads their matching cart
  Future<List<Cart>> _loadUserCart() async {
    if (await _userService.getLoginType() == LoginType.firebase) {
      return [];
    }

    final userData = await _userService.getUserData();
    final int userId = int.tryParse(userData['id']?.toString() ?? '') ?? 1;
    return await CartService().getCartByUserId(userId);
  }

  // This function loops through all items and adds up the total cost for each one
  double _calculateSubtotal(List<CartProduct> items) {
    double subtotal = 0.0;
    for (var item in items) {
      subtotal += item.price * item.quantity;
    }
    return subtotal;
  }

  // Build the cart screen with a list of items and a checkout button
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;

    return SafeArea(
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: FutureBuilder<List<Cart>>(
          future: _cartFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(32.r),
                  child: const CircularProgressIndicator(),
                ),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: CustomText(
                  text: 'Error: ${snapshot.error}',
                  fontSize: 14.sp,
                ),
              );
            }

            final carts = snapshot.data ?? []; 
            final cartItems = carts.expand((cart) => cart.products).toList();

            if (cartItems.isEmpty) {
              return Center(
                child: CustomText(
                  text: 'Carts is empty',
                  fontSize: 14.sp,
                ),
              );
            }

            final double subtotal = _calculateSubtotal(cartItems);

            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                    itemCount: cartItems.length,
                    separatorBuilder: (context, index) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      final cartItem = cartItems[index];

                      return GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CartDetailScreen(cartItem: cartItem),
                            ),
                          );
                          // Refresh cart when returning from details
                          _refreshCart();
                        },
                        child: Card(
                          elevation: 1,
                          color: theme.cardColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(12.r),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: Image.network(
                                    cartItem.thumbnail ?? '',
                                    width: 70.w,
                                    height: 70.h,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.image, size: 40),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: cartItem.title,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        color: isDarkMode ? Colors.white : Colors.black87,
                                      ),
                                      SizedBox(height: 4.h),
                                      CustomText(
                                        text: '\$${cartItem.price.toStringAsFixed(2)}',
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.amber[700], 
                                      ),
                                      SizedBox(height: 4.h),
                                      CustomText(
                                        text: '12% off • \$${(cartItem.price * cartItem.quantity).toStringAsFixed(2)} total',
                                        fontSize: 11.sp,
                                        color: isDarkMode ? Colors.white54 : Colors.grey,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(6.r),
                                      decoration: BoxDecoration(
                                        color: Colors.amber[400],
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      child: Icon(Icons.add, size: 16.sp, color: Colors.black),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(vertical: 6.h),
                                      child: CustomText(
                                        text: '${cartItem.quantity}',
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.bold,
                                        color: isDarkMode ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.all(6.r),
                                      decoration: BoxDecoration(
                                        color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      child: Icon(
                                        Icons.remove, 
                                        size: 16.sp, 
                                        color: isDarkMode ? Colors.white : Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: 'Subtotal:',
                            fontSize: 14.sp,
                            color: isDarkMode ? Colors.white70 : Colors.grey[700],
                          ),
                          CustomText(
                            text: '\$${subtotal.toStringAsFixed(2)}',
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber[700],
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber[400],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () {
                            // Handle order confirmation logic here
                          },
                          child: CustomText(
                            text: 'Confirm Order',
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}