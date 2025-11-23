import 'package:firebase_database/firebase_database.dart';
import '../models/order_model.dart';

/// Order Service - Handles all database CRUD operations for orders
/// CRUD = Create, Read, Update, Delete
class OrderService {
  // Reference to 'orders' node in Firebase Realtime Database
  final DatabaseReference _ordersRef = FirebaseDatabase.instance.ref('orders');

  /// CREATE: Add a new order to database
  Future<void> addOrder(OrderModel order) async {
    try {
      // Save order data to Firebase using order ID as key
      await _ordersRef.child(order.id).set(order.toMap());
    } catch (e) {
      throw 'Failed to add order: $e';
    }
  }

  /// READ: Get all orders from database as a Stream
  /// Stream means data updates automatically when database changes
  Stream<List<OrderModel>> getOrders() {
    return _ordersRef.onValue.map((event) {
      final List<OrderModel> orders = [];
      
      // Check if data exists
      if (event.snapshot.value != null) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        
        // Convert each item in database to OrderModel object
        data.forEach((key, value) {
          orders.add(OrderModel.fromMap(value, key));
        });
        
        // Sort orders by creation date (newest first)
        orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
      
      return orders;
    });
  }

  /// READ: Get a single order by ID
  Future<OrderModel?> getOrderById(String id) async {
    try {
      final snapshot = await _ordersRef.child(id).get();
      
      if (snapshot.exists) {
        return OrderModel.fromMap(
          snapshot.value as Map<dynamic, dynamic>,
          id,
        );
      }
      return null;
    } catch (e) {
      throw 'Failed to get order: $e';
    }
  }

  /// UPDATE: Modify an existing order
  Future<void> updateOrder(OrderModel order) async {
    try {
      // Update order data in Firebase
      await _ordersRef.child(order.id).update(order.toMap());
    } catch (e) {
      throw 'Failed to update order: $e';
    }
  }

  /// DELETE: Remove an order from database
  Future<void> deleteOrder(String id) async {
    try {
      // Remove order from Firebase
      await _ordersRef.child(id).remove();
    } catch (e) {
      throw 'Failed to delete order: $e';
    }
  }

  /// HELPER: Generate a unique ID for new orders
  String generateOrderId() {
    return _ordersRef.push().key ?? DateTime.now().millisecondsSinceEpoch.toString();
  }
}
