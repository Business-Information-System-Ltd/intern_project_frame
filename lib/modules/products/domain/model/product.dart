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
    this.shopId,
    this.description,
    this.model,
    this.warranty,
  });

  final int id;
  final String name;
  final String brand;
  final String categoryName;
  final String shopName;
  final String price;
  final double availableQuantity;
  final String? imageUrl;

  // Product Detail Fields
  final int? shopId;
  final String? description;
  final String? model;
  final String? warranty;

  bool get isInStock => availableQuantity > 0;
}
