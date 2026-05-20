import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import 'dart:typed_data';
import 'dart:convert'; // Added for base64 encoding

// DbService handles all communication with Firestore
class DbService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // READ PRODUCTS
  Stream<List<ProductModel>> getProducts() {
    return _firestore.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ProductModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  // CREATE PRODUCT: Saves the product to Firestore Database
  Future<void> addProduct(ProductModel product, Uint8List? imageBytes) async {
    String imageUrl = product.imageUrl;
    
    // Instead of Firebase Storage, we convert the Image to a long Base64 String!
    // This allows us to save the actual image data straight into the text database!
    if (imageBytes != null) {
      imageUrl = base64Encode(imageBytes); 
    }

    // Save product text data and encoded image to Firestore
    await _firestore.collection('products').add({
      'name': product.name,
      'price': product.price,
      'description': product.description,
      'imageUrl': imageUrl,
    });
  }

  // UPDATE PRODUCT: Edits an existing product
  Future<void> updateProduct(String productId, ProductModel updatedProduct, Uint8List? imageBytes) async {
    String imageUrl = updatedProduct.imageUrl;
    
    // If Admin selects a new image, encode it!
    if (imageBytes != null) {
      imageUrl = base64Encode(imageBytes); 
    }

    await _firestore.collection('products').doc(productId).update({
      'name': updatedProduct.name,
      'price': updatedProduct.price,
      'description': updatedProduct.description,
      'imageUrl': imageUrl,
    });
  }

  // DELETE PRODUCT
  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }

  // CREATE ORDER
  Future<void> placeOrder(OrderModel order) async {
    await _firestore.collection('orders').add(order.toMap());
  }

  // GET SPECIFIC USER ORDERS
  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore.collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList();
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Safe Local Sort!
      return orders;
    });
  }

  // GET ALL ORDERS
  Stream<List<OrderModel>> getAllOrders() {
    return _firestore.collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  // UPDATE ORDER
  Future<void> updateOrderStatus(String orderId, String status) async {
    await _firestore.collection('orders').doc(orderId).update({'status': status});
  }
}
