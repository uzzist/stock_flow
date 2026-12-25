import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDatasource {
  Future<List<ProductModel>> fetchProducts();
  Future<List<CategoryModel>> fetchCategories();
}

class ProductRemoteDatasourceImpl implements ProductRemoteDatasource {
  final DioClient _dioClient;

  ProductRemoteDatasourceImpl(this._dioClient);

  @override
  Future<List<ProductModel>> fetchProducts() async {
    final response = await _dioClient.get(
      ApiEndpoints.products,
      queryParameters: {
        'limit': 0,
        'select': 'title,sku,category,price,stock,description,thumbnail,meta',
      },
    );
    final products = (response as Map<String, dynamic>)['products'] as List;
    return [
      for (final json in products)
        ProductModel.fromJson(json as Map<String, dynamic>),
    ];
  }

  @override
  Future<List<CategoryModel>> fetchCategories() async {
    final response = await _dioClient.get(ApiEndpoints.productCategories);
    return [
      for (final json in response as List)
        CategoryModel.fromJson(json as Map<String, dynamic>),
    ];
  }
}
