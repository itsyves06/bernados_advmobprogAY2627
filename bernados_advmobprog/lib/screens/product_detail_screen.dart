// Enhancement 2: Add details page when clicked the card
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/product.dart';
import '../widgets/custom_text.dart';
import '../services/cart_service.dart';
import '../services/user_service.dart';

class ProductDetailScreen extends StatefulWidget { // This screen displays the details of a selected product.
  final Product product; // This is the product that will be displayed on this screen.

  const ProductDetailScreen({super.key, required this.product}); 

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // add to cart
  final CartService _cartService = CartService();
  final UserService _userService = UserService();
  bool _isLoading = false;

  // add to cart
  Future<int> _getUserId() async {
    if (await _userService.getLoginType() == LoginType.firebase) {
      return 1; 
    }
    final userData = await _userService.getUserData();
    return int.tryParse(userData['id']?.toString() ?? '') ?? 1;
  }

  // add to cart
  void _handleAddToCart() async {
    setState(() {
      _isLoading = true;
    });

    final int userId = await _getUserId();
    
    final bool success = await _cartService.addToCart(
      userId: userId,
      product: widget.product,
      quantity: 1,
    );

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: CustomText(
          text: success 
              ? 'Successfully added ${widget.product.title} to cart!' 
              : 'Failed to add product to cart.',
          fontSize: 13.sp,
          color: Colors.white,
        ),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) { 
    return Scaffold(
      appBar: AppBar( 
        title: CustomText( 
          text: widget.product.title, 
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          maxLines: 1,
          overflow: TextOverflow.ellipsis, // This ensures the title doesn't overflow the app bar.
        ),
      ),
      body: SingleChildScrollView( // This allows the user to scroll through the product details if they don't fit on the screen.
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect( // This clips the product image to have rounded corners.
                borderRadius: BorderRadius.circular(12.r),
                child: Image.network(
                  widget.product.thumbnail, 
                  height: 250.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.image, size: 64),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            CustomText(
              text: widget.product.title,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(height: 8.h),
            CustomText(
              text: "\$${widget.product.price.toStringAsFixed(2)}", // This displays the product price.
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              // color can be customized based on your theme
            ),
            SizedBox(height: 16.h),
            const Divider(),
            SizedBox(height: 16.h),
            CustomText( // This displays the product description.
              text: "Description",
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(height: 8.h),
            CustomText(
              text: widget.product.description, 
              fontSize: 14.sp,
            ),
          ],
        ),
      ),
      // add to cart
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16.r),
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SizedBox(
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
            onPressed: _isLoading ? null : _handleAddToCart,
            child: _isLoading
                ? SizedBox(
                    height: 20.h,
                    width: 20.w,
                    child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                  )
                : CustomText(
                    text: 'Add to Cart',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
          ),
        ),
      ),
    );
  }
}