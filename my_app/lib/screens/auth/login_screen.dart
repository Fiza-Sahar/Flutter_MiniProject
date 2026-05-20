import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import 'signup_screen.dart';
import '../../services/auth_service.dart';
import '../admin/admin_dashboard.dart';
import '../user/user_main_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // TEXT CONTROLLERS TO CAPTURE USER EMAIL AND PASSWORD
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // LOGIN FUNCTION
  void _login() async {
    // 1. VALIDATE FORM FIRST
    if (!_formKey.currentState!.validate()) return;
    
    setState(() { _isLoading = true; });
    
    try {
      // 2. CALL AUTH SERVICE TO LOGIN
      var user = await _authService.login(_emailController.text.trim(), _passController.text.trim());
      
      if (user != null) {
        // 3. IF LOGIN SUCCESS, CHECK ROLE AND GO TO DASHBOARD
        if (user.role == 'admin') {
          // ADMIN GOES TO ADMIN DASHBOARD
          Get.off(() => AdminDashboard());
        } else {
          // USER GOES TO USER MAIN SCREEN
          Get.off(() => UserMainScreen());
        }
      }
    } catch (e) {
      // SHOW ERROR IF LOGIN FAILS
      Get.snackbar(
        "Login Failed", 
        e.toString(), 
        backgroundColor: Colors.redAccent, 
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM
      );
    }
    setState(() { _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // BACKGROUND DECORATION WITH GRADIENT
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF5722), Color(0xFFFF9800)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 10,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                  children: [
                    // LOCK ICON
                    Icon(Icons.lock_outline, size: 60, color: Color(0xFFFF5722)),
                    SizedBox(height: 20),
                    Text("Welcome Back", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueGrey[900])),
                    Text("Login to continue", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                    SizedBox(height: 40),
                    
                    // EMAIL FIELD
                    TextFormField(
                      controller: _emailController, 
                      decoration: InputDecoration(
                        labelText: "Email Address",
                        prefixIcon: Icon(Icons.email_outlined, color: Color(0xFFFF5722)),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Please enter an email';
                        if (!value.contains('@')) return 'Enter a valid email address';
                        return null;
                      },
                    ),
                    SizedBox(height: 20),
                    
                    // PASSWORD FIELD
                    TextFormField(
                      controller: _passController, 
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: Icon(Icons.lock_outline, color: Color(0xFFFF5722)),
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter a password';
                        if (value.length < 6) return 'Password must be at least 6 characters';
                        return null;
                      },
                    ),
                    SizedBox(height: 30),
                    
                    // LOGIN BUTTON OR LOADING INDICATOR
                    _isLoading 
                      ? CircularProgressIndicator(color: Color(0xFFFF5722)) 
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _login,
                            child: Text("LOGIN", style: TextStyle(letterSpacing: 1.5)),
                          ),
                        ),
                    SizedBox(height: 20),
                    
                    // NAVIGATION TO SIGNUP SCREEN
                    TextButton(
                      onPressed: () => Get.to(() => SignupScreen()), // GO TO SIGNUP PAGE
                      child: Text("Don't have an account? Sign up"),
                    )
                  ],
                ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
