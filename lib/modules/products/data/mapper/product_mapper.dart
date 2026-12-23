import '../dto/product_dto.dart';
import '../../domain/model/product.dart';

class ProductMapper {
  static Product toModel(ProductDto dto) {
    return Product(
      id: dto.id,
      name: dto.productName,
      brand: dto.brand,
      categoryName: dto.categoryName,
      shopName: dto.shopName,
      price: dto.price,
      availableQuantity: dto.availableQuantity,
      imageUrl: dto.productImg,
    );
  }
}