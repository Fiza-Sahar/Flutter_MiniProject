import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX
import '../services/auth_service.dart';
import '../screens/auth/login_screen.dart';
import '../screens/user/user_home_screen.dart';
import '../screens/user/cart_screen.dart';
import '../screens/user/user_orders_screen.dart';
import '../screens/user/profile_screen.dart';

class MainDrawer extends StatelessWidget {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Drawer Header - Profile and Email
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF5722), Color(0xFFFF9800)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            ),
            accountName: Text("E-Commerce User", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), 
            accountEmail: Text("Happy Shopping!"),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Color(0xFFFF5722)),
            ),
          ),
          
          // 1. HOME OPTION
          ListTile(
            leading: Icon(Icons.home_outlined, color: Color(0xFFFF5722)),
            title: Text("Home Page"),
            onTap: () => Get.to(() => UserHomeScreen()), // SIMPLY GO TO HOME
          ),

          // 2. CART OPTION
          ListTile(
            leading: Icon(Icons.shopping_cart_outlined, color: Color(0xFFFF5722)),
            title: Text("My Cart"),
            onTap: () => Get.to(() => CartScreen()), // GO TO CART
          ),

          // 3. ORDERS OPTION
          ListTile(
            leading: Icon(Icons.list_alt_outlined, color: Color(0xFFFF5722)),
            title: Text("My Orders"),
            onTap: () => Get.to(() => UserOrdersScreen()), // GO TO ORDERS
          ),

          // 4. PROFILE OPTION
          ListTile(
            leading: Icon(Icons.person_outline, color: Color(0xFFFF5722)),
            title: Text("My Profile"),
            onTap: () => Get.to(() => ProfileScreen()), // GO TO PROFILE
          ),

          Divider(),
          
          // LOGOUT OPTION
          ListTile(
            leading: Icon(Icons.logout, color: Colors.redAccent),
            title: Text("Logout", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            onTap: () async {
              await _authService.logout();
              // USE GET.OFFALL TO CLEAR ALL SCREENS AND GO TO LOGIN
              Get.offAll(() => LoginScreen());
            },
          ),
          SizedBox(height: 30),
        ],
      ),
    );
  }
}
