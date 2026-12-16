import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/cart_provider.dart';
import 'order_tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() =>
      _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _commentController = TextEditingController();

  DeliveryMethod _method = DeliveryMethod.courier;

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    _commentController.dispose();

    super.dispose();
  }

  Future<void> _confirmOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<CartProvider>();

    try {
      final order = await cart.placeOrder(
        method: _method,
        address: _method == DeliveryMethod.courier
            ? 'Алматы, ${_addressController.text.trim()}'
            : 'Учебная точка самовывоза FoodGo',
        phone: _phoneController.text,
        comment: _commentController.text,
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => OrderTrackingScreen(order: order),
        ),
            (route) => route.isFirst,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка сохранения заказа'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    final deliveryFee = FoodOrder.feeFor(
      _method,
      cart.totalPrice,
    );

    final total = cart.totalPrice + deliveryFee;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Оформление заказа'),
      ),

      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Способ получения',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  avatar: const Icon(Icons.delivery_dining),
                  label: const Text('Курьер'),
                  selected: _method == DeliveryMethod.courier,
                  onSelected: cart.placing
                      ? null
                      : (_) {
                    setState(() {
                      _method = DeliveryMethod.courier;
                    });
                  },
                ),

                ChoiceChip(
                  avatar: const Icon(Icons.storefront),
                  label: const Text('Самовывоз'),
                  selected: _method == DeliveryMethod.pickup,
                  onSelected: cart.placing
                      ? null
                      : (_) {
                    setState(() {
                      _method = DeliveryMethod.pickup;
                    });
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            if (_method == DeliveryMethod.courier) ...[
              const ListTile(
                leading: Icon(Icons.location_on_outlined),
                title: Text('Алматы'),
              ),

              TextFormField(
                controller: _addressController,
                enabled: !cart.placing,
                decoration: const InputDecoration(
                  labelText: 'Адрес доставки',
                  hintText: 'Улица, дом, квартира',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 5) {
                    return 'Введите полный адрес';
                  }

                  return null;
                },
              ),
            ] else
              const Text(
                'Учебная точка самовывоза FoodGo, Алматы',
              ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _phoneController,
              enabled: !cart.placing,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Номер телефона',
                hintText: '+7 700 000 00 00',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              validator: (value) {
                final digits = (value ?? '').replaceAll(
                  RegExp(r'\D'),
                  '',
                );

                if (digits.length < 10 || digits.length > 15) {
                  return 'Введите корректный номер';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _commentController,
              enabled: !cart.placing,
              maxLines: 2,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'Комментарий к заказу',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Способ оплаты',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Card(
              child: ListTile(
                leading: Icon(Icons.payments_outlined),
                title: Text('Оплата при получении'),
                subtitle: Text('Учебный режим'),
              ),
            ),

            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ваш заказ',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    for (final item in cart.lines)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${item.recipe.name} × ${item.quantity}',
                        ),
                        subtitle: Text('${item.subtotal} ₸'),
                      ),

                    const Divider(),

                    Text('Блюда: ${cart.totalPrice} ₸'),

                    Text(
                      deliveryFee == 0
                          ? 'Доставка: бесплатно'
                          : 'Доставка: $deliveryFee ₸',
                    ),

                    const Divider(),

                    Text(
                      'Итого: $total ₸',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            FilledButton(
              onPressed: cart.placing || cart.count == 0
                  ? null
                  : _confirmOrder,
              child: cart.placing
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
                  : const Text('Подтвердить заказ'),
            ),
          ],
        ),
      ),
    );
  }
}