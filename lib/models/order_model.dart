/// Order Model - Represents a single order in the cafe
/// This is like a blueprint that defines what data each order has
class OrderModel {
  final String id;           // Unique ID for each order
  final String name;         // Name of the order (e.g., "Cappuccino")
  final double price;        // Price of the order
  final String imageUrl;     // URL of the order image
  final DateTime createdAt;  // When the order was created

  OrderModel({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.createdAt,
  });

  /// Convert Order object to Map (for saving to Firebase)
  /// Firebase stores data as key-value pairs (Map)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'createdAt': createdAt.millisecondsSinceEpoch, // Convert DateTime to number
    };
  }

  /// Create Order object from Map (when reading from Firebase)
  /// This converts Firebase data back into an Order object
  factory OrderModel.fromMap(Map<dynamic, dynamic> map, String id) {
    return OrderModel(
      id: id,
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  /// Create a copy of this order with some fields changed (useful for updates)
  OrderModel copyWith({
    String? id,
    String? name,
    double? price,
    String? imageUrl,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
