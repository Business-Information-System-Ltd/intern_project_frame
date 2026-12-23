import '../../data/repository/product_repository.dart';
import '../../domain/model/product.dart';

class ProductController {
  ProductController(this._repository);

  final ProductRepository _repository;

  Future<List<Product>> loadProducts() {
    return _repository.getProducts();
  }
}
