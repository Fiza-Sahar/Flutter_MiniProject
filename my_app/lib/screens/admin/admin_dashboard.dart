import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import 'add_product_screen.dart';
import 'manage_products_screen.dart';
import 'admin_orders_screen.dart';
import '../../services/auth_service.dart';
import '../../widgets/main_drawer.dart'; 
import '../auth/login_screen.dart';

class AdminDashboard extends StatelessWidget {
  final AuthService _authService = AuthService();

  // LOGOUT FUNCTION FOR ADMIN
  void _logout() async {
    await _authService.logout();
    // CLEAR ALL SCREENS AND GO TO LOGIN
    Get.offAll(() => LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MainDrawer(), // ACCESS SIDE MENU
      appBar: AppBar(
        title: Text("Admin Portal"),
        actions: [
          IconButton(icon: Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. ADD PRODUCT BUTTON
            ElevatedButton.icon(
              icon: Icon(Icons.add),
              label: Text("Add New Product"),
              style: ElevatedButton.styleFrom(padding: EdgeInsets.all(20)),
              onPressed: () => Get.to(() => AddProductScreen()), // USE GETX TO GO TO ADD SCREEN
            ),
            SizedBox(height: 10),
            
            // 2. MANAGE PRODUCTS BUTTON (EDIT/DELETE)
            ElevatedButton.icon(
              icon: Icon(Icons.edit),
              label: Text("Manage Products"),
              style: ElevatedButton.styleFrom(padding: EdgeInsets.all(20)),
              onPressed: () => Get.to(() => ManageProductsScreen()), // USE GETX TO GO TO MANAGE SCREEN
            ),
            SizedBox(height: 10),
            
            // 3. VIEW ORDERS BUTTON
            ElevatedButton.icon(
              icon: Icon(Icons.receipt),
              label: Text("View All Orders"),
              style: ElevatedButton.styleFrom(padding: EdgeInsets.all(20)),
              onPressed: () => Get.to(() => AdminOrdersScreen()), // USE GETX TO GO TO ORDERS SCREEN
            ),
          ],
        ),
      ),
    );
  }
}
