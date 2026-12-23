import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/bs_api_client_provider.dart';
import '../../data/service/product_api_service.dart';
import '../../data/repository/product_repository.dart';
import '../../domain/model/product.dart';
import '../controller/product_controller.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ProductApiService(ref.watch(bsApiClientProvider)));
});

final productControllerProvider = Provider<ProductController>((ref) {
  return ProductController(ref.watch(productRepositoryProvider));
});

final productListProvider = FutureProvider.autoDispose<List<Product>>((ref) {
  return ref.watch(productControllerProvider).loadProducts();
});
