class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.categoryName,
    required this.shopName,
    required this.price,
    required this.availableQuantity,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String brand;
  final String categoryName;
  final String shopName;
  final String price;
  final double availableQuantity;
  final String? imageUrl;

  bool get isInStock => availableQuantity > 0;
}