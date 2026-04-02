import 'package:flutter/material.dart';
import '../data/api/api_client.dart';
import '../data/models/category_model.dart';
import '../data/models/product_model.dart';

class ProductProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  
  List<CategoryModel> categories = [];
  List<ProductModel> products = [];
  
  bool isLoading = true;
  String? errorMessage;
  String? selectedCategoryName; 

  Future<void> fetchInitialData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final response = await _apiClient.getData('/products/categories');

    if (response.statusCode == 200 && response.data != null) {
      final List<dynamic> data = response.data;
      categories = data.map((json) => CategoryModel.fromJson(json)).toList();
      
      await fetchProducts(null); 
    } else {
      errorMessage = 'Failed to load categories';
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProducts(String? categoryName) async {
    isLoading = true;
    selectedCategoryName = categoryName;
    notifyListeners();

    final String endpoint = categoryName == null
        ? '/products'
        : '/products/category/$categoryName';

    final response = await _apiClient.getData(endpoint);

    if (response.statusCode == 200 && response.data != null) {
      final List<dynamic> productsJson = response.data['products'];
      products = productsJson.map((json) => ProductModel.fromJson(json)).toList();
      isLoading = false;
    } else {
      errorMessage = 'Failed to load products';
      isLoading = false;
    }
    notifyListeners();
  }
}