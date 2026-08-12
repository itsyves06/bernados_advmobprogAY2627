// Enhancement 2: Add details page when clicked the card
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/product.dart';
import '../widgets/custom_text.dart';

class ProductDetailScreen extends StatelessWidget { // This screen displays the details of a selected product.
  final Product product; // This is the product that will be displayed on this screen.

  const ProductDetailScreen({super.key, required this.product}); 

  @override
  Widget build(BuildContext context) { // This builds the UI for the product detail screen.
    return Scaffold(
      appBar: AppBar( // This is the app bar that shows the product title.
        title: CustomText( // This is a custom text widget that displays the product title in the app bar.
          text: product.title, // This displays the product title in the app bar.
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
                  product.thumbnail, // This displays the product image from the network.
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
              text: product.title,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(height: 8.h),
            CustomText(
              text: "\$${product.price.toStringAsFixed(2)}", // This displays the product price.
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
              text: product.description, // This displays the product description text.
              fontSize: 14.sp,
            ),
          ],
        ),
      ),
    );
  }
}