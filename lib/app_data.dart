import 'package:flutter/material.dart';
import 'models/recipe.dart';

// Re-export: остальные файлы (cart_page, favorites_page, recipe_detail_page)
// продолжают писать только `import 'app_data.dart';` и видят класс Recipe.
export 'models/recipe.dart';

/// Начальные данные (seed). Кнопка "Reset Catalog" возвращает именно их.
final List<Recipe> recipes = [
  Recipe(
    id: 1,
    name: 'Паста Карбонара',
    image: 'https://images.unsplash.com/photo-1612874742237-6526221588e3?w=800',
    category: 'Паста',
    rating: 4.8,
    price: 2500,
    ingredients: [
      '200 г спагетти',
      '100 г бекона',
      '2 яйца',
      '50 г сыра пармезан',
      'Соль и чёрный перец',
    ],
    steps: [
      'Отварите спагетти в подсоленной воде.',
      'Нарежьте бекон и обжарьте на сковороде.',
      'Смешайте яйца с тёртым пармезаном и перцем.',
      'Добавьте горячие спагетти к бекону.',
      'Снимите сковороду с огня и быстро вмешайте яичную смесь.',
      'Подавайте блюдо горячим.',
    ],
  ),
  Recipe(
    id: 2,
    name: 'Салат Цезарь',
    image: 'https://images.unsplash.com/photo-1546793665-c74683f339c1?w=800',
    category: 'Салаты',
    rating: 4.9,
    price: 1800,
    ingredients: [
      '200 г куриного филе',
      '1 кочан салата',
      '50 г сухариков',
      '50 г сыра пармезан',
      '2 ст. л. соуса Цезарь',
      'Соль и перец',
    ],
    steps: [
      'Посолите и поперчите куриное филе.',
      'Обжарьте курицу до полной готовности, затем нарежьте кусочками.',
      'Промойте листья салата и порвите их руками.',
      'Добавьте курицу, сухарики и тёртый пармезан.',
      'Заправьте соусом Цезарь и аккуратно перемешайте.',
    ],
  ),
  Recipe(
    id: 3,
    name: 'Панкейки',
    image: 'https://images.unsplash.com/photo-1528207776546-365bb710ee93?w=800',
    category: 'Завтраки',
    rating: 4.7,
    price: 1500,
    ingredients: [
      '200 мл молока',
      '150 г муки',
      '1 яйцо',
      '2 ст. л. сахара',
      '1 ч. л. разрыхлителя',
      'Немного сливочного масла',
    ],
    steps: [
      'Смешайте яйцо, молоко и сахар.',
      'Добавьте муку и разрыхлитель.',
      'Перемешайте тесто до однородности.',
      'Разогрейте сковороду и слегка смажьте маслом.',
      'Жарьте небольшие панкейки с обеих сторон до золотистого цвета.',
      'Подавайте с фруктами, мёдом или вареньем.',
    ],
  ),
  Recipe(
    id: 4,
    name: 'Овощная пицца',
    image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
    category: 'Пицца',
    rating: 4.6,
    price: 3000,
    ingredients: [
      '1 основа для пиццы',
      '100 г томатного соуса',
      '150 г сыра моцарелла',
      '1 помидор',
      '1 сладкий перец',
      'Оливки по вкусу',
    ],
    steps: [
      'Разогрейте духовку до 220 °C.',
      'Распределите томатный соус по основе для пиццы.',
      'Добавьте нарезанные овощи и оливки.',
      'Посыпьте пиццу тёртой моцареллой.',
      'Выпекайте примерно 10–15 минут до готовности.',
    ],
  ),
  // Ещё 28 рецептов: вместе с первыми четырьмя в каталоге 32 элемента.
  ..._extraSeedRecipes(),
];

/// Данные для дополнительных рецептов (название, категория, рейтинг, цена).
class _SeedDish {
  final String name;
  final String category;
  final double rating;
  final int price;
  const _SeedDish(this.name, this.category, this.rating, this.price);
}

const List<_SeedDish> _extraSeedDishes = [
  _SeedDish('Суп-пюре из тыквы', 'Супы', 4.5, 1700),
  _SeedDish('Куриный бульон', 'Супы', 4.4, 1400),
  _SeedDish('Харчо', 'Супы', 4.6, 2100),
  _SeedDish('Грибной крем-суп', 'Супы', 4.7, 1900),
  _SeedDish('Бешбармак', 'Горячее', 4.9, 3500),
  _SeedDish('Манты', 'Горячее', 4.8, 2800),
  _SeedDish('Жаркое по-домашнему', 'Горячее', 4.5, 2900),
  _SeedDish('Стейк с овощами', 'Горячее', 4.7, 4500),
  _SeedDish('Куриные котлеты', 'Горячее', 4.3, 2000),
  _SeedDish('Картофельное пюре', 'Гарниры', 4.2, 900),
  _SeedDish('Гречка с грибами', 'Гарниры', 4.1, 1100),
  _SeedDish('Рис с овощами', 'Гарниры', 4.0, 1000),
  _SeedDish('Греческий салат', 'Салаты', 4.6, 1700),
  _SeedDish('Оливье', 'Салаты', 4.5, 1500),
  _SeedDish('Винегрет', 'Салаты', 4.2, 1200),
  _SeedDish('Капрезе', 'Салаты', 4.7, 2200),
  _SeedDish('Яичница с овощами', 'Завтраки', 4.3, 1000),
  _SeedDish('Овсяная каша с ягодами', 'Завтраки', 4.4, 1100),
  _SeedDish('Гранола с йогуртом', 'Завтраки', 4.5, 1300),
  _SeedDish('Блины', 'Завтраки', 4.8, 1400),
  _SeedDish('Маргарита', 'Пицца', 4.7, 2800),
  _SeedDish('Пепперони', 'Пицца', 4.8, 3200),
  _SeedDish('Лазанья', 'Паста', 4.9, 3300),
  _SeedDish('Паста Болоньезе', 'Паста', 4.7, 2600),
  _SeedDish('Спагетти с томатами', 'Паста', 4.4, 2000),
  _SeedDish('Чизкейк', 'Десерты', 4.9, 2400),
  _SeedDish('Шоколадный фондан', 'Десерты', 4.8, 2600),
  _SeedDish('Яблочный пирог', 'Десерты', 4.6, 1900),
];

/// Картинки для дополнительных рецептов (те же, что у первых четырёх).
const List<String> _seedImages = [
  'https://images.unsplash.com/photo-1612874742237-6526221588e3?w=800',
  'https://images.unsplash.com/photo-1546793665-c74683f339c1?w=800',
  'https://images.unsplash.com/photo-1528207776546-365bb710ee93?w=800',
  'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
];

const Map<String, int> _categoryImageIndex = {
  'Паста': 0,
  'Салаты': 1,
  'Завтраки': 2,
  'Пицца': 3,
};

List<Recipe> _extraSeedRecipes() {
  return [
    for (var i = 0; i < _extraSeedDishes.length; i++)
      Recipe(
        id: i + 5, // id 1-4 уже заняты первыми рецептами
        name: _extraSeedDishes[i].name,
        image: _seedImages[
        _categoryImageIndex[_extraSeedDishes[i].category] ??
            i % _seedImages.length],
        category: _extraSeedDishes[i].category,
        rating: _extraSeedDishes[i].rating,
        price: _extraSeedDishes[i].price,
        ingredients: const ['Основные продукты', 'Соль и специи'],
        steps: const [
          'Подготовьте ингредиенты.',
          'Приготовьте блюдо и подавайте горячим.',
        ],
      ),
  ];
}

/// Названия блюд для рецептов, которые "приходят с сервера" при pull-to-refresh.
class _Dish {
  final String name;
  final String category;
  const _Dish(this.name, this.category);
}

const List<_Dish> _newDishes = [
  _Dish('Борщ', 'Супы'),
  _Dish('Плов', 'Горячее'),
  _Dish('Лагман', 'Горячее'),
  _Dish('Сырники', 'Завтраки'),
  _Dish('Омлет', 'Завтраки'),
  _Dish('Тирамису', 'Десерты'),
];

class AppData extends ChangeNotifier {
  final Set<String> favorites = {};
  final Map<String, int> cart = {};

  // ---------- Каталог на главной (LW8) ----------

  /// Рецепты, которые сейчас показаны на главной (их можно удалять и обновлять).
  final List<Recipe> catalog = List.of(recipes);

  /// Все рецепты, которые когда-либо появлялись в каталоге.
  /// Нужны корзине и избранному: рецепт убрали с главной, но он мог остаться в корзине.
  final List<Recipe> allRecipes = List.of(recipes);

  int _generatedCount = 0;
  int _nextId = 100;

  /// Pull-to-refresh: создаёт новый рецепт и кладёт его в начало каталога (index 0).
  void addNewRecipeToTop() {
    final n = _generatedCount++;
    final dish = _newDishes[n % _newDishes.length];
    final round = n ~/ _newDishes.length;

    final recipe = Recipe(
      id: _nextId++,
      name: round == 0 ? dish.name : '${dish.name} #${round + 1}',
      image: recipes[n % recipes.length].image,
      category: dish.category,
      rating: (40 + n % 10) / 10,
      price: 1200 + (n % 8) * 300,
      ingredients: const ['Основные продукты', 'Соль и специи'],
      steps: const [
        'Подготовьте ингредиенты.',
        'Приготовьте блюдо и подавайте горячим.',
      ],
    );

    allRecipes.add(recipe);
    catalog.insert(0, recipe);
  }

  /// Удаляет рецепт из каталога и возвращает его прежний индекс (для UNDO).
  int removeFromCatalog(Recipe recipe) {
    final index = catalog.indexWhere((r) => r.id == recipe.id);
    if (index != -1) {
      catalog.removeAt(index);
    }
    return index;
  }

  /// UNDO: возвращает рецепт на исходное место.
  void restoreToCatalog(Recipe recipe, int index) {
    if (catalog.any((r) => r.id == recipe.id)) return;

    final safeIndex = index < 0
        ? 0
        : (index > catalog.length ? catalog.length : index);
    catalog.insert(safeIndex, recipe);
  }

  /// Кнопка "Reset Catalog": возвращает начальные данные.
  void resetCatalog() {
    catalog
      ..clear()
      ..addAll(recipes);
  }

  // ---------- Избранное ----------

  bool isFavorite(Recipe recipe) {
    return favorites.contains(recipe.name);
  }

  void toggleFavorite(Recipe recipe) {
    if (!favorites.add(recipe.name)) {
      favorites.remove(recipe.name);
    }
    notifyListeners();
  }

  // ---------- Корзина ----------

  void addToCart(Recipe recipe) {
    cart[recipe.name] = (cart[recipe.name] ?? 0) + 1;
    notifyListeners();
  }

  void changeQuantity(Recipe recipe, int change) {
    final quantity = (cart[recipe.name] ?? 0) + change;

    if (quantity <= 0) {
      cart.remove(recipe.name);
    } else {
      cart[recipe.name] = quantity;
    }

    notifyListeners();
  }

  int get cartCount {
    return cart.values.fold(0, (sum, quantity) => sum + quantity);
  }

  int get totalPrice {
    int total = 0;

    for (final recipe in allRecipes) {
      total += recipe.price * (cart[recipe.name] ?? 0);
    }

    return total;
  }
}

final AppData appData = AppData();