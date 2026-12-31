class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final int stock;
  final bool isActive;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.stock,
    required this.isActive,
  });

  factory Product.fromMap(Map<String, dynamic> map) => Product(
        id: map['id'].toString(),
        name: map['name'] as String? ?? '',
        description: map['description'] as String? ?? '',
        price: (map['price'] as num? ?? 0).toDouble(),
        imageUrl: map['image_url'] as String? ?? '',
        category: map['category'] as String? ?? 'General',
        stock: (map['stock'] as num? ?? 0).toInt(),
        isActive: map['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toInsertMap() => {
        'name': name,
        'description': description,
        'price': price,
        'image_url': imageUrl,
        'category': category,
        'stock': stock,
        'is_active': isActive,
      };
}
