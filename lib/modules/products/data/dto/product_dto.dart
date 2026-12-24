class ProductDto {
  const ProductDto({
    required this.id,
    required this.productName,
    required this.brand,
    required this.categoryName,
    required this.shopName,
    required this.price,
    required this.availableQuantity,
    this.productImg,
    this.shopId,
    this.description,
    this.model,
    this.warranty,
  });

  final int id;
  final String productName;
  final String brand;
  final String categoryName;
  final String shopName;
  final String price;
  final double availableQuantity;
  final String? productImg;

  // Product Detail Fields
  final int? shopId;
  final String? description;
  final String? model;
  final String? warranty;

  factory ProductDto.fromJson(Map<String, dynamic> json) {
    return ProductDto(
      id: json['id'] as int,
      productName: json['product_name'] as String,
      brand: json['brand'] as String,
      categoryName: json['category_name'] as String,
      shopName: json['shop_name'] as String,
      price: json['price'].toString(),
      availableQuantity: double.parse(json['available_quantity'].toString()),
      productImg: json['product_img']?.toString(),

      shopId: json['shop_id'] == null
          ? null
          : int.parse(json['shop_id'].toString()),
      description: json['description']?.toString(),
      model: json['model']?.toString(),
      warranty: json['warranty']?.toString(),
    );
  }
}
