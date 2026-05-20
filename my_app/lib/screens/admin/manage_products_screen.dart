import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import '../../services/db_service.dart';
import '../../models/product_model.dart';
import '../../widgets/base64_image_widget.dart';
import 'edit_product_screen.dart';

class ManageProductsScreen extends StatelessWidget {
  final DbService _dbService = DbService();

  // FUNCTION TO SHOW DELETE DIALOG
  void _confirmDelete(ProductModel product) {
    // USING GET.DIALOG INSTEAD OF SHOWDIALOG - IT IS MUCH EASIER
    Get.dialog(
      AlertDialog(
        title: Text("Delete Product", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to delete '${product.name}'?"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Get.back(), // CLOSE THE DIALOG
            child: Text("CANCEL", style: TextStyle(color: Colors.grey[700]))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              // 1. DELETE FROM FIREBASE
              _dbService.deleteProduct(product.id);
              // 2. CLOSE DIALOG
              Get.back();
              // 3. SHOW SUCCESS MESSAGE
              Get.snackbar(
                "Deleted", 
                "Product removed successfully!",
                backgroundColor: Colors.orange,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM
              );
            }, 
            child: Text("DELETE", style: TextStyle(color: Colors.white)),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Manage Products"),
        elevation: 0,
      ),
      // GET LIST OF PRODUCTS AS A STREAM (REAL-TIME UPDATES)
      body: StreamBuilder<List<ProductModel>>(
        stream: _dbService.getProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return Center(child: Text("No Products to manage.", style: TextStyle(fontSize: 18, color: Colors.grey)));

          final products = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.all(12),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                elevation: 4,
                margin: EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      // PRODUCT IMAGE PREVIEW
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 70, height: 70,
                          child: product.imageUrl.isNotEmpty 
                            ? Base64ImageWidget(base64String: product.imageUrl, fit: BoxFit.cover) 
                            : Container(color: Colors.grey[200], child: Icon(Icons.image, color: Colors.grey)),
                        ),
                      ),
                      SizedBox(width: 16),
                      // PRODUCT NAME AND PRICE
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey[900]), maxLines: 1, overflow: TextOverflow.ellipsis),
                            SizedBox(height: 5),
                            Text('Rs. ${product.price.toInt()}', style: TextStyle(fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      // EDIT AND DELETE BUTTONS
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            decoration: BoxDecoration(color: Colors.blue[50], shape: BoxShape.circle),
                            child: IconButton(
                              icon: Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => Get.to(() => EditProductScreen(product: product)), // GO TO EDIT PAGE
                            ),
                          ),
                          SizedBox(width: 8),
                          Container(
                            decoration: BoxDecoration(color: Colors.red[50], shape: BoxShape.circle),
                            child: IconButton(
                              icon: Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () => _confirmDelete(product), // SHOW DELETE DIALOG
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
