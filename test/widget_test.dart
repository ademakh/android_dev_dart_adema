import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:project_android/models/recipe.dart';
import 'package:project_android/models/order.dart';
import 'package:project_android/providers/cart_provider.dart';
import 'package:project_android/services/local_storage.dart';
import 'package:project_android/services/deep_links.dart';
import 'package:project_android/screens/cart_page.dart';

import 'package:shared_preferences/shared_preferences.dart';

const recipe = Recipe(
  id: 1,
  name: 'Паста',
  image: '',
  category: 'Паста',
  rating: 4.8,
  price: 2500,
  ingredients: [],
  steps: [],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    await LocalStorage.init();
  });

  test('Cart quantity and total price', () async {
    final cart = CartProvider();

    cart.add(recipe);
    cart.add(recipe);

    expect(cart.count, 2);
    expect(cart.totalPrice, 5000);

    await cart.flush();

    cart.dispose();
  });

  test('Cart persists after restart', () async {
    final cart = CartProvider();

    cart.add(recipe);

    await cart.flush();

    final restoredCart = CartProvider();

    expect(restoredCart.count, 1);
    expect(restoredCart.totalPrice, 2500);

    cart.dispose();
    restoredCart.dispose();
  });

  test('Delivery fee', () {
    expect(FoodOrder.feeFor(DeliveryMethod.courier, 2500), 500);

    expect(FoodOrder.feeFor(DeliveryMethod.pickup, 2500), 0);
  });

  test('Deep link parsing', () {
    final uri = Uri.parse('narxoz://store/product/1');

    expect(DeepLinks.recipeId(uri), 1);
  });

  testWidgets('Empty cart screen', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CartProvider(),

        child: const MaterialApp(home: CartPage()),
      ),
    );

    expect(find.text('Корзина пока пустая'), findsOneWidget);
  });
}
