import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import '../../services/auth_service.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // TEXT CONTROLLERS FOR USER INPUT
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // SIGNUP FUNCTION
  void _signup() async {
    // 1. VALIDATE INPUTS
    if (!_formKey.currentState!.validate()) return;
    
    setState(() { _isLoading = true; });
    
    try {
      // 2. REGISTER USER IN FIREBASE
      var user = await _authService.register(
        _emailController.text.trim(),
        _passController.text.trim(),
        _nameController.text.trim()
      );
      
      if (user != null) {
        // 3. LOGOUT AUTOMATICALLY SO THEY MUST LOGIN MANUALLY
        await _authService.logout();
        
        // SHOW SUCCESS MESSAGE
        Get.snackbar(
          "Success", 
          "Account created! Please login now.",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM
        );
        
        // GO TO LOGIN SCREEN
        Get.off(() => LoginScreen());
      }
    } catch (e) {
      // SHOW ERROR MESSAGE
      Get.snackbar(
        "Signup Error", 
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
        // BEAUTIFUL GRADIENT BACKGROUND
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
                    // USER PLUS ICON
                    Icon(Icons.person_add_alt_1, size: 60, color: Color(0xFFFF5722)),
                    SizedBox(height: 20),
                    Text("Create Account", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueGrey[900])),
                    Text("Sign up to get started", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                    SizedBox(height: 40),
                    
                    // FULL NAME FIELD
                    TextFormField(
                      controller: _nameController, 
                      decoration: InputDecoration(
                        labelText: "Full Name",
                        prefixIcon: Icon(Icons.person_outline, color: Color(0xFFFF5722)),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Please enter your name';
                        return null;
                      },
                    ),
                    SizedBox(height: 20),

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
                    
                    // REGISTER BUTTON
                    _isLoading 
                      ? CircularProgressIndicator(color: Color(0xFFFF5722)) 
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _signup,
                            child: Text("REGISTER", style: TextStyle(letterSpacing: 1.5)),
                          ),
                        ),
                    SizedBox(height: 20),
                    
                    // GO BACK TO LOGIN
                    TextButton(
                      onPressed: () => Get.off(() => LoginScreen()), // GO TO LOGIN PAGE
                      child: Text("Already have an account? Log in"),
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
