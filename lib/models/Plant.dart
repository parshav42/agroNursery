// TODO Implement this library.// lib/models/Plant.dart

class Plant {
  final String id;
  final String name;
  final double price;
  final int stock;
  final String? description; // optional

  Plant({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.description,
  });

  // Factory constructor to create a Plant from JSON (Map)
  factory Plant.fromJson(Map<String, dynamic> json) {
    return Plant(
      id: json['id'] ?? json['_id'] ?? '', // support _id or id
      name: json['name'] ?? '',
      price: (json['price'] is int) ? (json['price'] as int).toDouble() : (json['price'] ?? 0.0),
      stock: json['stock'] ?? 0,
      description: json['description'],
    );
  }

  // Convert Plant to JSON Map (optional, useful for sending data)
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'stock': stock,
        'description': description,
      };
}
