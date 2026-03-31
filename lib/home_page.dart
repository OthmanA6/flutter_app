import 'api_client.dart';
import 'category_model.dart';
import 'product_model.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiClient _apiClient = ApiClient();

  List<CategoryModel> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    final response = await _apiClient.getData('/products/categories');

    if (response.statusCode == 200 && response.data != null) {
      final List<dynamic> data = response.data;
      _categories = data.map((json) => CategoryModel.fromJson(json)).toList();
      _isLoading = false;
      setState(() {});
    } else {
      _errorMessage = 'Failed to load categories';
      _isLoading = false;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Products')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
              ElevatedButton(
                onPressed: () {
                  _isLoading = true;
                  _errorMessage = null;
                  setState(() {});
                  _fetchCategories();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return DefaultTabController(
      length: _categories.length + 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Products'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              const Tab(text: 'All Products'),
              ..._categories.map((category) => Tab(text: category.name)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const ProductListView(categoryName: null),
            ..._categories.map((category) {
              return ProductListView(categoryName: category.slug);
            }),
          ],
        ),
      ),
    );
  }
}

class ProductListView extends StatefulWidget {
  final String? categoryName;

  const ProductListView({super.key, required this.categoryName});

  @override
  State<ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<ProductListView> {
  final ApiClient _apiClient = ApiClient();

  List<ProductModel> _products = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    final String endpoint = widget.categoryName == null
        ? '/products'
        : '/products/category/${widget.categoryName}';

    final response = await _apiClient.getData(endpoint);

    if (response.statusCode == 200 && response.data != null) {
      final List<dynamic> productsJson = response.data['products'];
      _products = productsJson
          .map((json) => ProductModel.fromJson(json))
          .toList();
      _isLoading = false;
      setState(() {});
    } else {
      _errorMessage = 'Failed to load products';
      _isLoading = false;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: () {
                _isLoading = true;
                _errorMessage = null;
                setState(() {});
                _fetchProducts();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_products.isEmpty) {
      return const Center(child: Text('No products found in this category.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8.0),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
          child: ListTile(
            contentPadding: const EdgeInsets.all(8.0),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Image.network(
                product.thumbnail,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.image_not_supported,
                  size: 60,
                  color: Colors.grey,
                ),
              ),
            ),
            title: Text(
              product.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      },
    );
  }
}
