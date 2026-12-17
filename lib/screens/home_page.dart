import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_data.dart';
import '../providers/cart_provider.dart';

import '../services/menu_api.dart';
import '../services/secure_session.dart';

import '../widgets/app_drawer.dart';
import '../widgets/notes_view.dart';
import '../widgets/recipe_grid_card.dart';
import '../widgets/recipe_list_item.dart';

import 'cart_page.dart';
import 'favorites_page.dart';
import 'recipe_detail_page.dart';
import 'orders_history_screen.dart';
import 'registration_page.dart';
import 'photo_diary_screen.dart';
import 'login_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  Timer? _debounce;

  String _search = '';
  String? _category;

  bool _loading = false;
  bool _error = false;
  bool _grid = true;
  bool _notes = false;

  @override
  void initState() {
    super.initState();

    final cached = MenuApi.cached();

    if (cached.isNotEmpty) {
      appData.replaceOnlineRecipes(cached);
    }

    _loadMenu();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();

    super.dispose();
  }

  Future<void> _loadMenu() async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _error = false;
    });

    try {
      final recipes = await MenuApi.fetchMenu();

      if (!mounted) return;

      appData.replaceOnlineRecipes(recipes);

      setState(() {
        _category = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _onSearch(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;

      setState(() {
        _search = value.trim().toLowerCase();
      });
    });
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _openRecipe(Recipe recipe) {
    _open(RecipeDetailPage(recipe: recipe));
  }

  void _deleteRecipe(Recipe recipe) {
    final index = appData.removeFromCatalog(recipe);

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${recipe.name} скрыто'),

        action: SnackBarAction(
          label: 'Вернуть',

          onPressed: () {
            appData.restoreToCatalog(recipe, index);

            if (mounted) {
              setState(() {});
            }
          },
        ),
      ),
    );
  }

  Widget _dishCard(Recipe recipe, Widget child) {
    return Dismissible(
      key: ValueKey(recipe.id),

      direction: DismissDirection.endToStart,

      background: Container(
        color: Colors.red.shade100,
        alignment: Alignment.centerRight,

        padding: const EdgeInsets.all(12),

        child: const Icon(Icons.visibility_off, color: Colors.red),
      ),

      onDismissed: (_) => _deleteRecipe(recipe),

      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    final categories = appData.catalog
        .map((recipe) => recipe.category)
        .toSet()
        .toList();

    final filteredRecipes = appData.catalog.where((recipe) {
      final matchesSearch =
          recipe.name.toLowerCase().contains(_search) ||
          recipe.category.toLowerCase().contains(_search);

      final matchesCategory = _category == null || recipe.category == _category;

      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      drawer: const AppDrawer(),

      appBar: AppBar(
        title: Text(
          _notes ? 'Заметки' : 'FoodGo',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            tooltip: 'Избранное',

            icon: const Icon(Icons.favorite_border),

            onPressed: () {
              _open(const FavoritesPage());
            },
          ),

          IconButton(
            tooltip: 'Корзина',

            icon: Badge(
              isLabelVisible: cart.count > 0,

              label: Text('${cart.count}'),

              child: const Icon(Icons.shopping_bag_outlined),
            ),

            onPressed: () {
              _open(const CartPage());
            },
          ),


          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),

            onSelected: (value) async {
              if (value == 'diary') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PhotoDiaryScreen()),
                );
              } else if (value == 'login') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              } else if (value == 'register') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegistrationPage()),
                );
              } else if (value == 'logout') {
                try {
                  await SecureSession.signOut();

                  if (!mounted) return;

                  setState(() {});
                } catch (_) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Не удалось выйти из аккаунта'),
                    ),
                  );
                }
              }
            },

            itemBuilder: (context) => [
              const PopupMenuItem(value: 'diary', child: Text('Photo Diary')),

              if (!SecureSession.isLoggedIn) ...[
                const PopupMenuItem(value: 'login', child: Text('Войти')),

                const PopupMenuItem(
                  value: 'register',
                  child: Text('Зарегистрироваться'),
                ),
              ] else
                const PopupMenuItem(value: 'logout', child: Text('Выйти')),
            ],
          ),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _notes ? 2 : 0,

        onDestinationSelected: (index) {
          if (index == 1) {
            _open(const OrdersHistoryScreen());
            return;
          }

          setState(() {
            _notes = index == 2;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Каталог',
          ),

          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Заказы',
          ),

          NavigationDestination(
            icon: Icon(Icons.sticky_note_2_outlined),
            label: 'Заметки',
          ),
        ],
      ),

      body: _notes
          ? const NotesView()
          : RefreshIndicator(
              onRefresh: _loadMenu,

              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),

                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Container(
                            width: double.infinity,

                            padding: const EdgeInsets.all(20),

                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,

                              borderRadius: BorderRadius.circular(20),
                            ),

                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  'Что сегодня на обед?',
                                  style: TextStyle(
                                    fontSize: 24,

                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                SizedBox(height: 8),

                                Text('Алматы • Доставка и самовывоз'),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          TextField(
                            controller: _searchController,

                            onChanged: _onSearch,

                            decoration: InputDecoration(
                              hintText: 'Найти блюдо...',

                              prefixIcon: const Icon(Icons.search),

                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),

                              suffixIcon: IconButton(
                                icon: const Icon(Icons.clear),

                                onPressed: () {
                                  _searchController.clear();
                                  _debounce?.cancel();

                                  setState(() {
                                    _search = '';
                                  });
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          if (_loading)
                            const Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,

                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),

                                SizedBox(width: 12),

                                Expanded(
                                  child: Text('Загрузка онлайн-меню...'),
                                ),
                              ],
                            ),

                          if (_error)
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),

                                child: Column(
                                  children: [
                                    const Text(
                                      'Ошибка подключения. '
                                      'Показаны доступные блюда.',
                                    ),

                                    TextButton.icon(
                                      onPressed: _loadMenu,

                                      icon: const Icon(Icons.refresh),

                                      label: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          if (!_loading && !_error)
                            const Text('Меню обновлено'),

                          const SizedBox(height: 12),

                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,

                            child: Row(
                              children: [
                                ChoiceChip(
                                  label: const Text('Все'),

                                  selected: _category == null,

                                  onSelected: (_) {
                                    setState(() {
                                      _category = null;
                                    });
                                  },
                                ),

                                for (final category in categories)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8),

                                    child: ChoiceChip(
                                      label: Text(category),

                                      selected: _category == category,

                                      onSelected: (_) {
                                        setState(() {
                                          _category = category;
                                        });
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Меню (${filteredRecipes.length})',

                                  style: const TextStyle(
                                    fontSize: 20,

                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              IconButton(
                                icon: const Icon(Icons.view_list),

                                onPressed: () {
                                  setState(() {
                                    _grid = false;
                                  });
                                },
                              ),

                              IconButton(
                                icon: const Icon(Icons.grid_view),

                                onPressed: () {
                                  setState(() {
                                    _grid = true;
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (filteredRecipes.isEmpty)
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const Text('Блюда не найдены'),

                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              _debounce?.cancel();

                              setState(() {
                                _search = '';
                                _category = null;

                                appData.resetCatalog();
                              });
                            },

                            child: const Text('Сбросить'),
                          ),
                        ],
                      ),
                    )
                  else if (_grid)
                    SliverPadding(
                      padding: const EdgeInsets.all(12),

                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 250,
                              mainAxisExtent: 270,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),

                        delegate: SliverChildBuilderDelegate((context, index) {
                          final recipe = filteredRecipes[index];

                          return _dishCard(
                            recipe,

                            RecipeGridCard(
                              recipe: recipe,

                              onTap: () {
                                _openRecipe(recipe);
                              },
                            ),
                          );
                        }, childCount: filteredRecipes.length),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final recipe = filteredRecipes[index];

                        return _dishCard(
                          recipe,

                          RecipeListItem(
                            recipe: recipe,

                            onTap: () {
                              _openRecipe(recipe);
                            },
                          ),
                        );
                      }, childCount: filteredRecipes.length),
                    ),
                ],
              ),
            ),
    );
  }
}
