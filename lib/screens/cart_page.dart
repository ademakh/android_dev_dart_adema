import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import 'checkout_screen.dart';
import 'recipe_detail_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Корзина'),
        actions: [
          IconButton(
            tooltip: 'Очистить корзину',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: cart.count == 0
                ? null
                : () => context.read<CartProvider>().clear(),
          ),
        ],
      ),

      body: cart.lines.isEmpty
          ? const Center(child: Text('Корзина пока пустая'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cart.lines.length,
              itemBuilder: (context, index) {
                final item = cart.lines[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),

                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RecipeDetailPage(recipe: item.recipe),
                              ),
                            );
                          },
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              item.recipe.image,
                              width: 65,
                              height: 65,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const Icon(Icons.restaurant),
                            ),
                          ),
                          title: Text(item.recipe.name),
                          subtitle: Text('${item.recipe.price} ₸ / порция'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () {
                              context.read<CartProvider>().remove(item.recipe);
                            },
                          ),
                        ),

                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            IconButton.outlined(
                              icon: const Icon(Icons.remove),
                              onPressed: () {
                                context.read<CartProvider>().setQuantity(
                                  item.recipe,
                                  item.quantity - 1,
                                );
                              },
                            ),

                            Text('${item.quantity}'),

                            IconButton.outlined(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                context.read<CartProvider>().add(item.recipe);
                              },
                            ),

                            Text(
                              '${item.subtotal} ₸',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      bottomNavigationBar: cart.lines.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Итого: ${cart.totalPrice} ₸',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),

                  const SizedBox(height: 12),

                  FilledButton.icon(
                    icon: const Icon(Icons.delivery_dining),
                    label: const Text('Оформить заказ'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CheckoutScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
