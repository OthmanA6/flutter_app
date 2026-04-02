import 'cart_page.dart';
import 'providers/cart_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/api/api_client.dart';
import '../data/models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).fetchInitialData();
      Provider.of<CartProvider>(context, listen: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return DefaultTabController(
      length: productProvider.categories.length + 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Products'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              onPressed: () {
                Provider.of<CartProvider>(context, listen: false).clearCart();
                Provider.of<AuthProvider>(context, listen: false).logout();

                if (!context.mounted) return;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
            ),

            IconButton(
              icon: const Icon(Icons.add_shopping_cart_outlined),
              onPressed: () {
                if (!context.mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CartPage()),
                );
              },
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              const Tab(text: 'All Products'),

              ...productProvider.categories.map(
                (category) => Tab(text: category.name),
              ),
            ],
          ),
        ),

        body: TabBarView(
          children: [
            const ProductListView(categoryName: null),

            ...productProvider.categories.map((category) {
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
      if (mounted) setState(() {});
    } else {
      _errorMessage = 'Failed to load products';
      _isLoading = false;
      if (mounted) setState(() {});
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
            leading: Image.network(
              product.thumbnail,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
            title: Text(
              product.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.add_box_outlined, color: Colors.green),
              onPressed: () {
                Provider.of<CartProvider>(
                  context,
                  listen: false,
                ).addItem(product);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('added to cart succesfuly'),
                    backgroundColor: Colors.green,
                    duration: const Duration(milliseconds: 500),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
