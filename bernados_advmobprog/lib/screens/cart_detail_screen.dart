import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/cart.dart';
import '../widgets/custom_text.dart';

// This is the screen that shows the details of a selected cart item from cart_screen. 

class CartDetailScreen extends StatelessWidget {
  final CartProduct cartItem;

  // This initializes the cart item so it can display all its details on this screen
  const CartDetailScreen({super.key, required this.cartItem});

  @override
  Widget build(BuildContext context) { 
    // Build the main scaffold with the product title in the app bar
    return Scaffold(
      appBar: AppBar(
        title: CustomText(
          text: cartItem.title,
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Display the product image with rounded corners, or show a placeholder if it fails to load
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Image.network(
                  cartItem.thumbnail ?? '',
                  height: 250.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 250.h,
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(Icons.image, size: 64, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 24.h),

            CustomText(
              text: cartItem.title,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(height: 8.h),

            // Show the unit price of the product with two decimal places
            CustomText(
              text: '\$${cartItem.price.toStringAsFixed(2)}',
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: Colors.amber[700],
            ),
            SizedBox(height: 16.h),

            // Display a box showing how many of this item are in the cart
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    text: 'Quantity in Cart:',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  CustomText(
                    text: '${cartItem.quantity}',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // Calculate and display the total price by multiplying unit price by quantity
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    text: 'Total Price:',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  CustomText(
                    text: '\$${(cartItem.price * cartItem.quantity).toStringAsFixed(2)}',
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber[700],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}