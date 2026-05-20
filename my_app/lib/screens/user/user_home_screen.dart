import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import '../../services/db_service.dart';
import '../../models/product_model.dart';
import '../../widgets/base64_image_widget.dart';
import '../../widgets/main_drawer.dart'; 
import 'product_detail_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';

class UserHomeScreen extends StatelessWidget {
  final DbService _dbService = DbService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      // THE SIDE MENU (DRAWER)
      drawer: MainDrawer(), 
      appBar: AppBar(
        title: Text("Premium Shop", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w900, fontSize: 26, letterSpacing: -0.5)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Promotional Banner
                  Container(
                    width: double.infinity,
                    height: 140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [Color(0xFFFF5722), Color(0xFFFF9800)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [BoxShadow(color: Color(0xFFFF5722).withOpacity(0.4), blurRadius: 10, offset: Offset(0, 5))]
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -20, top: -20,
                          child: Icon(Icons.shopping_bag, size: 150, color: Colors.white.withOpacity(0.1)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Mega Sale", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                              SizedBox(height: 5),
                              Text("Up to 50% off on all items", style: TextStyle(color: Colors.white, fontSize: 16)),
                            ],
                          ),
                        ),
                      ],
                    )
                  ),
                  SizedBox(height: 24),
                  

                  Text("Trending Products", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey[900])),
                ],
              ),
            ),
          ),
          
          // Stream of Products
          StreamBuilder<List<ProductModel>>(
            stream: _dbService.getProducts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
              if (!snapshot.hasData || snapshot.data!.isEmpty) return SliverToBoxAdapter(child: Center(child: Padding(padding: EdgeInsets.all(40), child: Text("No Products Yet", style: TextStyle(color: Colors.grey)))));

              final products = snapshot.data!;
              return SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, 
                    childAspectRatio: 0.8, 
                    crossAxisSpacing: 16, 
                    mainAxisSpacing: 16
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = products[index];
                      return InkWell(
                        // CLICKING ON CARD GOES TO DETAIL SCREEN
                        onTap: () => Get.to(() => ProductDetailScreen(product: product)), 
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, spreadRadius: 1)],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 1. PRODUCT IMAGE
                              Expanded(
                                flex: 5,
                                child: product.imageUrl.isNotEmpty
                                    ? Base64ImageWidget(base64String: product.imageUrl, fit: BoxFit.cover)
                                    : Container(color: Colors.grey[100], child: Icon(Icons.shopping_bag_outlined, size: 50, color: Colors.grey)),
                              ),
                              // 2. PRODUCT DETAILS
                              Expanded(
                                flex: 4,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name, 
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blueGrey[900]), 
                                        maxLines: 1, 
                                        overflow: TextOverflow.ellipsis
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Rs. ${product.price.toInt()}', 
                                        style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w900, fontSize: 16)
                                      ),
                                      Spacer(),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 32,
                                        child: ElevatedButton(
                                          onPressed: () {
                                            // ADD ITEM TO CART PROVIDER
                                            Provider.of<CartProvider>(context, listen: false).addToCart(product);
                                            // SHOW SUCCESS MESSAGE WITH GETX
                                            Get.snackbar(
                                              "Product Added", 
                                              "${product.name} is now in your cart!",
                                              backgroundColor: Colors.green,
                                              colorText: Colors.white,
                                              snackPosition: SnackPosition.BOTTOM,
                                              duration: Duration(seconds: 1)
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                            elevation: 0,
                                          ),
                                          child: Text("Add to Cart", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: products.length,
                  ),
                ),
              );
            },
          ),
          SliverToBoxAdapter(child: SizedBox(height: 20))
        ]
      )
    );
  }


}
