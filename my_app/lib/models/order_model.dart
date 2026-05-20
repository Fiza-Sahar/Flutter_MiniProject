import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item_model.dart';
import 'product_model.dart';

class OrderModel {
  final String orderId;
  final String userId;
  final List<CartItemModel> items;
  final double totalAmount;
  final String status; // Pending, Shipped, Delivered
  final DateTime createdAt;

  OrderModel({
    required this.orderId,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String docId) {
    return OrderModel(
      orderId: docId,
      userId: map['userId'] ?? '',
      items: (map['items'] as List<dynamic>?)?.map((item) {
            return CartItemModel(
              product: ProductModel.fromMap(
                  Map<String, dynamic>.from(item['product']), 
                  item['product']['id'] ?? '',
              ),
              quantity: item['quantity'] ?? 1,
            );
          }).toList() ?? [],
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'Pending',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'items': items.map((item) => {
        'product': item.product.toMap()..addAll({'id': item.product.id}),
        'quantity': item.quantity,
      }).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
