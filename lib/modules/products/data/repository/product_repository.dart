import '../../domain/model/product.dart';
import '../dto/product_dto.dart';
import '../mapper/product_mapper.dart';
import '../service/product_api_service.dart';

class ProductRepository {
  const ProductRepository(this._apiService);

  final ProductApiService _apiService;

  Future<List<Product>> getProducts() async {
    final response = await _apiService.getProducts();

    final data =
        response['results'] ??
        response['data'] ??
        response['items'] ??
        response['value'];

    if (data is! List) {
      throw const FormatException('Invalid product response format.');
    }

    final dtos = data
        .whereType<Map>()
        .map((json) => ProductDto.fromJson(Map<String, dynamic>.from(json)))
        .toList();

    return dtos.map(ProductMapper.toModel).toList();
  }
}
