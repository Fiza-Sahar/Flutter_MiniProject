import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/db_service.dart';
import '../../models/order_model.dart';

class UserOrdersScreen extends StatelessWidget {
  final DbService _dbService = DbService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Scaffold(body: Center(child: Text("Please login first.")));

    return Scaffold(
      appBar: AppBar(title: Text("My Orders")),
      body: StreamBuilder<List<OrderModel>>(
        stream: _dbService.getUserOrders(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return Center(child: Text("You have no orders."));

          final orders = snapshot.data!;
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: EdgeInsets.all(8),
                child: ExpansionTile(
                  title: Text('Order ID: #${order.orderId.substring(0, 8).toUpperCase()}', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
                  subtitle: Text('Total: Rs. ${order.totalAmount.toStringAsFixed(2)}\nStatus: ${order.status} • Date: ${order.createdAt.toLocal().toString().split(' ')[0]}'),
                  children: order.items.map((item) {
                    return ListTile(
                      title: Text(item.product.name),
                      trailing: Text('${item.quantity} x Rs. ${item.product.price}'),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
