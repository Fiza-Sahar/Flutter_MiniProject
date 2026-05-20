import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

// CartProvider is a state management class.
// It uses "ChangeNotifier" so it can notify any listening UI screens when data changes.
class CartProvider with ChangeNotifier {
  // This private list holds all the items currently in the cart.
  List<CartItemModel> _items = [];

  // A getter to allow other screens to securely read the list of items.
  List<CartItemModel> get items => _items;

  // Adds a product to the cart.
  void addToCart(ProductModel product) {
    // Check if the product is already in the cart
    int index = _items.indexWhere((item) => item.product.id == product.id);
    
    if (index >= 0) {
      // If it exists, just increase the quantity
      _items[index].quantity += 1;
    } else {
      // If it does not exist, add it as a new cart item with quantity 1
      _items.add(CartItemModel(product: product, quantity: 1));
    }
    
    // IMPORTANT: Tell the UI to rebuild and show the new cart data!
    notifyListeners();
  }

  // Removes a specific product from the cart completely.
  void removeFromCart(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  // Increases the quantity of a specific item by 1.
  void increaseQuantity(String productId) {
    int index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].quantity += 1;
      notifyListeners();
    }
  }

  // Decreases the quantity of a specific item by 1.
  void decreaseQuantity(String productId) {
    int index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        // If they have more than 1, just subtract
        _items[index].quantity -= 1;
      } else {
        // If they have exactly 1 and click minus, remove the item completely
        _items.removeAt(index);
      }
      notifyListeners(); // Refresh the UI
    }
  }

  // Calculates the combined price of all items in the cart
  double get totalPrice {
    double total = 0.0;
    // Loop through every item and multiply its price by its quantity
    for (var item in _items) {
      total += item.product.price * item.quantity;
    }
    return total; // Return the final math calculation
  }

  // Empties the cart, usually called after a successful checkout checkout.
  void clearCart() {
    _items = [];
    notifyListeners();
  }
}
