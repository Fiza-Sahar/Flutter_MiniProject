import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/base64_image_widget.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // ACCESS THE CART DATA USING PROVIDER
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Shopping Cart")),
      body: cart.items.isEmpty 
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // EMPTY CART VIEW
                Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[400]),
                SizedBox(height: 20),
                Text("Your cart is empty.", style: TextStyle(fontSize: 20, color: Colors.grey[600])),
              ],
            )
          )
        : Column(
            children: [
              // 1. LIST OF CART ITEMS
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (context, i) {
                    final item = cart.items[i];
                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            // ITEM IMAGE
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 80, height: 80,
                                child: item.product.imageUrl.isNotEmpty 
                                  ? Base64ImageWidget(base64String: item.product.imageUrl, fit: BoxFit.cover) 
                                  : Container(color: Colors.grey[200], child: Icon(Icons.image_outlined, color: Colors.grey)),
                              )
                            ),
                            SizedBox(width: 16),
                            // ITEM NAME AND PRICE
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  SizedBox(height: 5),
                                  Text('Rs. ${item.product.price.toInt()}', style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.bold)),
                                ],
                              )
                            ),
                            // QUANTITY CONTROLS (PLUS / MINUS)
                            Container(
                              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(icon: Icon(Icons.remove, size: 18), onPressed: () => cart.decreaseQuantity(item.product.id), color: Colors.redAccent),
                                  Text('${item.quantity}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  IconButton(icon: Icon(Icons.add, size: 18), onPressed: () => cart.increaseQuantity(item.product.id), color: Colors.green),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    );
                  },
                ),
              ),
              // 2. BOTTOM TOTAL AND CHECKOUT BUTTON
              Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, -5))],
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30))
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Total Amount", style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                          // SHOW TOTAL PRICE
                          Text("Rs. ${cart.totalPrice.toInt()}", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.blueGrey[900])),
                        ],
                      ),
                      SizedBox(height: 20),
                      // PROCEED TO CHECKOUT LINK
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () => Get.to(() => CheckoutScreen()), // USE GETX TO GO TO CHECKOUT
                          child: Text("PROCEED TO CHECKOUT", style: TextStyle(fontSize: 16, letterSpacing: 1.2)),
                        ),
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
    );
  }
}
