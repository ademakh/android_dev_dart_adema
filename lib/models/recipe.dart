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
}