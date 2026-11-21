class Recipe {
  final int id;
  final String name;
  final String image;
  final String category;
  final double rating;
  final int price;
  final List<String> ingredients;
  final List<String> steps;

  const Recipe({
    required this.id,
    required this.name,
    required this.image,
    required this.category,
    required this.rating,
    required this.price,
    required this.ingredients,
    required this.steps,
  });

  // Рецепт -> Map (для сохранения корзины в JSON)
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'image': image,
        'category': category,
        'rating': rating,
        'price': price,
        'ingredients': ingredients,
        'steps': steps,
      };

  // Map -> Рецепт
  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: ((json['id'] as num?) ?? 0).toInt(),
      name: (json['name'] as String?) ?? '',
      image: (json['image'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      rating: ((json['rating'] as num?) ?? 0).toDouble(),
      price: ((json['price'] as num?) ?? 0).toInt(),
      ingredients: List<String>.from((json['ingredients'] as List?) ?? []),
      steps: List<String>.from((json['steps'] as List?) ?? []),
    );
  }
}
