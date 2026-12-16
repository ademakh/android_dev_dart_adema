import 'dart:async';

import 'package:flutter/material.dart';

import '../models/order.dart';

class OrderTrackingScreen extends StatefulWidget {
  final FoodOrder order;

  const OrderTrackingScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState
    extends State<OrderTrackingScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) return;

        setState(() {});

        if (widget.order.statusAt(DateTime.now()) ==
            OrderStatus.delivered) {
          timer.cancel();
        }
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final currentStatus = order.statusAt(DateTime.now());

    final icons = [
      Icons.check_circle_outline,
      Icons.restaurant,
      order.method == DeliveryMethod.pickup
          ? Icons.storefront
          : Icons.delivery_dining,
      Icons.done_all,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Отслеживание заказа'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(
            icons[currentStatus.index],
            color: Theme.of(context).colorScheme.primary,
            size: 80,
          ),

          const SizedBox(height: 16),

          Text(
            'Заказ №${order.id}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            order.statusLabel(currentStatus),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20),
          ),

          const SizedBox(height: 16),

          LinearProgressIndicator(
            value: (currentStatus.index + 1) / 4,
          ),

          const SizedBox(height: 24),

          for (final status in OrderStatus.values)
            Card(
              child: ListTile(
                leading: Icon(
                  status.index <= currentStatus.index
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,

                  color: status.index <= currentStatus.index
                      ? Colors.green
                      : Colors.grey,
                ),

                title: Text(order.statusLabel(status)),

                subtitle: status == currentStatus
                    ? const Text('Текущий этап')
                    : null,
              ),
            ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Информация о заказе',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text('Адрес: ${order.address}'),
                  Text('Телефон: ${order.phone}'),

                  for (final item in order.lines)
                    Text(
                      '${item.recipe.name} × ${item.quantity}'
                          ' — ${item.subtotal} ₸',
                    ),

                  Text('Доставка: ${order.deliveryFee} ₸'),

                  const Divider(),

                  Text(
                    'Итого: ${order.total} ₸',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Демонстрационный режим: статус меняется '
                'каждые 15 секунд.',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Назад'),
          ),
        ],
      ),
    );
  }
}