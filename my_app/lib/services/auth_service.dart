import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

// AuthService handles all communication with Firebase Authentication
class AuthService {
  // Get an instance of FirebaseAuth to handle login/register mechanisms
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // Get an instance of Cloud Firestore to read/write user roles and details
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // This stream continuously listens to whether the user is logged in or logged out.
  Stream<User?> get userStream => _auth.authStateChanges();

  // LOGIN FUNCTION
  // We make this Future async because waiting for internet/network responses takes time.
  Future<UserModel?> login(String email, String password) async {
    try {
      // 1. Ask Firebase to sign in with email and password
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      
      // 2. If login is successful, get their extra data (like their 'role') from Firestore
      if (cred.user != null) {
        DocumentSnapshot doc = await _firestore.collection('users').doc(cred.user!.uid).get();
        if (doc.exists) {
          // 3. Convert the Firestore data back into our UserModel object and return it
          return UserModel.fromMap(doc.data() as Map<String, dynamic>);
        }
      }
    } catch (e) {
      // If login fails (wrong password, account not found), print error and throw it back to the UI
      print("Login Error: $e");
      rethrow;
    }
    return null;
  }

  // REGISTER FUNCTION
  Future<UserModel?> register(String email, String password, String name) async {
    try {
      // 1. Create a new account in Firebase Authentication
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      
      if (cred.user != null) {
        // 2. Prepare our UserModel properties
        UserModel newUser = UserModel(
          uid: cred.user!.uid, // Use the generated Firebase UID
          email: email,
          role: 'user', // By default, anyone signing up is a normal 'user', not an 'admin'
          name: name,
        );
        
        // 3. Save these extra details to the 'users' collection in Firestore Database
        await _firestore.collection('users').doc(cred.user!.uid).set(newUser.toMap());
        return newUser; // Return the user so the app can log them in
      }
    } catch (e) {
      print("Register Error: $e");
      rethrow;
    }
    return null;
  }

  // LOGOUT FUNCTION
  // Simply tells Firebase Auth to sign the user out.
  Future<void> logout() async {
    await _auth.signOut();
  }

  // GET USER DETAILS
  // A simple helper function to fetch a specific user's document from the database
  Future<UserModel?> getUserDetails(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      print("Get User Error: $e");
    }
    return null;
  }
}
