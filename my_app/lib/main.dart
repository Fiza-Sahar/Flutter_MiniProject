import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'package:device_preview/device_preview.dart';

import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'screens/auth/splash_screen.dart';

void main() async {
  // ENSURE FLUTTER IS INITIALIZED
  WidgetsFlutterBinding.ensureInitialized();

  // INITIALIZE FIREBASE
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // RUN APP WITH DEVICE PREVIEW
  runApp(
    DevicePreview(
      enabled: true,
      builder: (context) => MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],

      child: GetMaterialApp(
        // DEVICE PREVIEW SETTINGS
        useInheritedMediaQuery: true,
        builder: DevicePreview.appBuilder,
        locale: DevicePreview.locale(context),

        // APP SETTINGS
        title: 'Flutter E-Commerce',
        debugShowCheckedModeBanner: false,

        // APP THEME
        theme: ThemeData(
          // PRIMARY COLORS
          primaryColor: Color(0xFFFF5722),
          scaffoldBackgroundColor: Color(0xFFF3F4F6),

          // APPBAR THEME
          appBarTheme: AppBarTheme(
            backgroundColor: Color(0xFFFF5722),
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
            iconTheme: IconThemeData(
              color: Colors.white,
            ),
          ),

          // COLOR SCHEME
          colorScheme: ColorScheme.light(
            primary: Color(0xFFFF5722),
            secondary: Color(0xFFFF9800),
          ),

          // ELEVATED BUTTON THEME
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFFF5722),
              foregroundColor: Colors.white,
              elevation: 5,
              padding: EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // TEXT BUTTON THEME
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: Color(0xFFFF5722),
              textStyle: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // CARD THEME
          cardTheme: CardThemeData(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Colors.white,
            margin: EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 8,
            ),
          ),

          // INPUT FIELD THEME
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              vertical: 18,
              horizontal: 20,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Color(0xFFFF5722),
                width: 2,
              ),
            ),

            labelStyle: TextStyle(
              color: Colors.grey[600],
            ),
          ),

          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),

        // FIRST SCREEN
        home: SplashScreen(),
      ),
    );
  }
}