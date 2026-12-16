import 'cart_line.dart';

enum DeliveryMethod {
  courier,
  pickup,
}

enum OrderStatus {
  accepted,
  cooking,
  onTheWay,
  delivered,
}

class FoodOrder {
  final String id;
  final DateTime createdAt;
  final List<CartLine> lines;
  final DeliveryMethod method;
  final String address;
  final String phone;
  final String comment;
  final int deliveryFee;

  FoodOrder({
    required this.id,
    required this.createdAt,
    required List<CartLine> lines,
    required this.method,
    required this.address,
    required this.phone,
    required this.comment,
    required this.deliveryFee,
  }) : lines = List.unmodifiable(lines);

  int get subtotal =>
      lines.fold(0, (sum, item) => sum + item.subtotal);

  int get total => subtotal + deliveryFee;

  static int feeFor(DeliveryMethod method, int subtotal) {
    if (method == DeliveryMethod.pickup || subtotal >= 10000) {
      return 0;
    }
    return 500;
  }

  OrderStatus statusAt(DateTime now) {
    final seconds = now.difference(createdAt).inSeconds;

    if (seconds >= 45) return OrderStatus.delivered;
    if (seconds >= 30) return OrderStatus.onTheWay;
    if (seconds >= 15) return OrderStatus.cooking;

    return OrderStatus.accepted;
  }

  String statusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.accepted:
        return 'Заказ принят';

      case OrderStatus.cooking:
        return 'Заказ готовится';

      case OrderStatus.onTheWay:
        return method == DeliveryMethod.pickup
            ? 'Готов к выдаче'
            : 'Курьер в пути';

      case OrderStatus.delivered:
        return method == DeliveryMethod.pickup
            ? 'Заказ выдан'
            : 'Заказ доставлен';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'lines': lines.map((item) => item.toJson()).toList(),
    'method': method.name,
    'address': address,
    'phone': phone,
    'comment': comment,
    'deliveryFee': deliveryFee,
  };

  factory FoodOrder.fromJson(Map<String, dynamic> json) {
    return FoodOrder(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lines: (json['lines'] as List<dynamic>)
          .map((item) =>
          CartLine.fromJson(item as Map<String, dynamic>))
          .toList(),
      method: DeliveryMethod.values.byName(
        json['method'] as String,
      ),
      address: json['address'] as String,
      phone: json['phone'] as String,
      comment: json['comment'] as String,
      deliveryFee: (json['deliveryFee'] as num).toInt(),
    );
  }
}