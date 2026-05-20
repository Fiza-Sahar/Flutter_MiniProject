import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import '../../services/db_service.dart';
import '../../models/order_model.dart';

class AdminOrdersScreen extends StatelessWidget {
  // SERVICE TO TALK TO FIREBASE
  final DbService _dbService = DbService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("All Orders")),
      // STREAM BUILDER GETS LIVE UPDATES WHENEVER AN ORDER IS PLACED
      body: StreamBuilder<List<OrderModel>>(
        stream: _dbService.getAllOrders(),
        builder: (context, snapshot) {
          // SHOW LOADING SPINNER
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
          
          // IF NO ORDERS EXIST
          if (!snapshot.hasData || snapshot.data!.isEmpty) return Center(child: Text("No Orders Found"));

          final orders = snapshot.data!;
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                child: ListTile(
                  // SHOW SHORT ORDER ID
                  title: Text('Order ID: #${order.orderId.isNotEmpty ? order.orderId.substring(0, 8).toUpperCase() : "..."}', style: TextStyle(fontWeight: FontWeight.bold)),
                  // SHOW PRICE AND CURRENT STATUS
                  subtitle: Text('Total: Rs. ${order.totalAmount.toInt()}\nStatus: ${order.status}'),
                  isThreeLine: true,
                  // DROPDOWN TO CHANGE ORDER STATUS
                  trailing: DropdownButton<String>(
                    value: order.status,
                    items: ['Pending', 'Shipped', 'Delivered'].map((status) {
                      return DropdownMenuItem(value: status, child: Text(status));
                    }).toList(),
                    onChanged: (newStatus) {
                      if (newStatus != null) {
                        // UPDATE STATUS IN FIREBASE
                        _dbService.updateOrderStatus(order.orderId, newStatus);
                        // SHOW A SMALL MESSAGE
                        Get.snackbar("Status Updated", "Order is now $newStatus");
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
