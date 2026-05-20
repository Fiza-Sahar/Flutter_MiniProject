import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/base64_image_widget.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final ProductModel product;

  ProductDetailScreen({required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // BACK ICON STYLE
        iconTheme: IconThemeData(color: Colors.blueGrey[900]), 
        actions: [
          // QUICK GO TO CART BUTTON
          IconButton(
            icon: Icon(Icons.shopping_cart_outlined), 
            onPressed: () => Get.to(() => CartScreen()) // USE GETX TO GO TO CART
          ),
        ],
      ),
      extendBodyBehindAppBar: true, // IMAGE WILL BE BEHIND APP BAR FOR BEAUTY
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. PRODUCT IMAGE HERO SECTION
            Container(
              height: 400,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))]
              ),
              clipBehavior: Clip.antiAlias,
              child: product.imageUrl.isNotEmpty
                  ? Base64ImageWidget(base64String: product.imageUrl, fit: BoxFit.cover)
                  : Icon(Icons.image_outlined, size: 100, color: Colors.grey[400]),
            ),
            
            // 2. PRODUCT DETAILS SECTION
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // PRODUCT NAME
                      Expanded(child: Text(product.name, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueGrey[900]))),
                      SizedBox(width: 10),
                      // PRODUCT PRICE
                      Text('Rs. ${product.price.toInt()}', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.secondary)),
                    ],
                  ),
                  SizedBox(height: 30),
                  
                  // DESCRIPTION HEADER & TEXT
                  Text("Description", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey[800])),
                  SizedBox(height: 10),
                  Text(product.description, style: TextStyle(fontSize: 16, height: 1.5, color: Colors.grey[700])),
                  
                  SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
      
      // 3. BOTTOM ADD TO CART BUTTON
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, -5))]
        ),
        child: SafeArea(
          child: SizedBox(
            height: 60,
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: Icon(Icons.shopping_bag_outlined),
              onPressed: () {
                // ADD TO CART USING PROVIDER
                Provider.of<CartProvider>(context, listen: false).addToCart(product);
                // SHOW SUCCESS MESSAGE USING GETX
                Get.snackbar(
                  "Added to Cart", 
                  "${product.name} is now ready for order!",
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                  borderRadius: 12,
                  margin: EdgeInsets.all(15)
                );
              },
              label: Text("ADD TO CART", style: TextStyle(fontSize: 18, letterSpacing: 1.2)),
            ),
          ),
        ),
      ),
    );
  }
}
