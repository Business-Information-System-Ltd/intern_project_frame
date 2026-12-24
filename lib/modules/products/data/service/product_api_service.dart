import '../../../../core/api/bs_api_client.dart';
import '../../../../core/api/bs_crud_api_service.dart';

class ProductApiService {
  ProductApiService(BsApiClient client)
    : _crud = BsCrudApiService(
        client: client,
        basePath: '/inventory/products/',
      );

  final BsCrudApiService _crud;

  Future<Map<String, dynamic>> getProducts() {
    return _crud.list();
  }
}
