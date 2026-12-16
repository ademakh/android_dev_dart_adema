import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/cart_bloc.dart';
import '../models/product.dart';
import '../services/product_api.dart';
import 'cart_screen.dart';
import 'home_page.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  bool _loading = true;
  ApiException? _error; // ошибка, когда показать нечего
  String? _offlineMessage; // ошибка, когда показываем сохранённый кэш
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// showSpinner = true: первая загрузка и кнопка "Retry Connection".
  /// showSpinner = false: pull-to-refresh (список остаётся на экране).
  Future<void> _load({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final products = await ProductApi.fetchProducts();
      if (!mounted) return;
      setState(() {
        _products = products;
        _loading = false;
        _error = null;
        _offlineMessage = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      final cached = ProductApi.loadCached();
      if (cached.isNotEmpty) {
        // Ошибка есть, но есть и сохранённые данные -> показываем их
        setState(() {
          _products = cached;
          _loading = false;
          _error = null;
          _offlineMessage = e.message;
        });
      } else {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  IconData _iconFor(ApiErrorType type) {
    switch (type) {
      case ApiErrorType.network:
        return Icons.wifi_off;
      case ApiErrorType.server:
        return Icons.cloud_off;
      case ApiErrorType.client:
      case ApiErrorType.unknown:
        return Icons.error_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cloud Product Explorer'),
        actions: [
          IconButton(
            tooltip: 'Мои рецепты',
            icon: const Icon(Icons.restaurant_menu),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HomePage()),
              );
            },
          ),
          // Живой бейдж корзины (BlocBuilder)
          BlocBuilder<CartBloc, CartState>(
            buildWhen: (prev, curr) => prev.count != curr.count,
            builder: (context, state) {
              return IconButton(
                tooltip: 'Корзина',
                icon: Badge(
                  isLabelVisible: state.count > 0,
                  label: Text('${state.count}'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Состояние 1: Loading
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Состояние 3: Error + Retry (когда нет даже кэша)
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _iconFor(_error!.type),
                size: 80,
                color: Colors.grey.shade500,
              ),
              const SizedBox(height: 16),
              Text(
                _error!.message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry Connection'),
              ),
            ],
          ),
        ),
      );
    }

    // Состояние 2: Success (из сети или из кэша)
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        if (_offlineMessage != null)
          Container(
            width: double.infinity,
            color: scheme.errorContainer,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: scheme.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$_offlineMessage\nПоказаны сохранённые данные',
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _load(showSpinner: false),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: _products.length,
              separatorBuilder: (context, index) =>
              const Divider(height: 1, thickness: 0.5),
              itemBuilder: (context, index) {
                final product = _products[index];

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Hero(
                    tag: 'product_image_${product.id}',
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: Image.network(
                        product.imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(Icons.image),
                      ),
                    ),
                  ),
                  title: Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Row(
                    children: [
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text('${product.rating} (${product.reviewCount})'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Кнопка Add -> AddProductEvent в CartBloc
                      IconButton(
                        tooltip: 'Add',
                        icon: const Icon(
                          Icons.add_shopping_cart,
                          color: Colors.deepOrange,
                        ),
                        onPressed: () {
                          context
                              .read<CartBloc>()
                              .add(AddProductEvent(product));
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text('Добавлено в корзину'),
                                duration: Duration(milliseconds: 800),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                        },
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: product),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}