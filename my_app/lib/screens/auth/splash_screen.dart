import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import '../../services/auth_service.dart';
import '../admin/admin_dashboard.dart';
import '../user/user_main_screen.dart'; 
import 'login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    // Start checking login status as soon as app starts
    _checkAuth();
  }

  // THIS FUNCTION CHECKS IF USER IS ALREADY LOGGED IN
  void _checkAuth() async {
    await Future.delayed(Duration(seconds: 4)); // Wait for 2 seconds to show logo
    
    // Get the current user from Firebase
    User? currentUser = FirebaseAuth.instance.currentUser;
    
    if (currentUser != null) {
      try {
        // Get user role (admin or user) from Firestore
        UserModel? user = await _authService.getUserDetails(currentUser.uid);
        if (user != null) {
          if (user.role == 'admin') {
            // GO TO ADMIN DASHBOARD
            Get.off(() => AdminDashboard());
          } else {
            // GO TO USER MAIN SCREEN
            Get.off(() => UserMainScreen());
          }
        } else {
          // IF NO USER DETAILS, GO TO LOGIN
          Get.off(() => LoginScreen());
        }
      } catch (e) {
        // ON ERROR, GO TO LOGIN
        Get.off(() => LoginScreen());
      }
    } else {
      // IF NOT LOGGED IN, GO TO LOGIN SCREEN
      Get.off(() => LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // APP LOGO ICON
            Icon(Icons.shopping_bag_outlined, size: 80, color: Color(0xFFFF5722)),
            SizedBox(height: 20),
            // APP NAME
            Text("Premium Store", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFFF5722))),
            SizedBox(height: 10),
            // LOADING INDICATOR
            CircularProgressIndicator(color: Color(0xFFFF5722)),
          ],
        ),
      ),
    );
  }
}
