import 'dart:async';
import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

/// Order Provider - Manages the state of orders throughout the app
/// This uses Provider pattern (like a smart clipboard that all screens can access)
class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();
  
  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _ordersSubscription;

  // Getters (read-only access to private variables)
  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Initialize - Start listening to database changes
  void initialize() {
    _listenToOrders();
  }

  /// Listen to real-time updates from Firebase
  void _listenToOrders() {
    _isLoading = true;
    notifyListeners();

    _ordersSubscription = _orderService.getOrders().listen(
      (ordersList) {
        _orders = ordersList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners(); // Tell all screens to rebuild with new data
      },
      onError: (error) {
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Add a new order
  Future<void> addOrder({
    required String name,
    required double price,
    required String imageUrl,
  }) async {
    try {
      _errorMessage = null;
      
      // Create new order with generated ID
      final order = OrderModel(
        id: _orderService.generateOrderId(),
        name: name,
        price: price,
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
      );

      await _orderService.addOrder(order);
      // No need to update _orders manually - the stream will auto-update!
      
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow; // Pass error to UI to show user
    }
  }

  /// Update an existing order
  Future<void> updateOrder({
    required String id,
    required String name,
    required double price,
    required String imageUrl,
  }) async {
    try {
      _errorMessage = null;
      
      // Find the existing order
      final existingOrder = _orders.firstWhere((order) => order.id == id);
      
      // Create updated version
      final updatedOrder = existingOrder.copyWith(
        name: name,
        price: price,
        imageUrl: imageUrl,
      );

      await _orderService.updateOrder(updatedOrder);
      
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Delete an order
  Future<void> deleteOrder(String id) async {
    try {
      _errorMessage = null;
      await _orderService.deleteOrder(id);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Clean up when provider is destroyed
  @override
  void dispose() {
    _ordersSubscription?.cancel();
    super.dispose();
  }
}
