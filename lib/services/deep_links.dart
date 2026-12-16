import '../app_data.dart';
import 'menu_api.dart';

class DeepLinks {
  static int? recipeId(Uri uri) {
    if (uri.scheme != 'narxoz' ||
        uri.host != 'store' ||
        uri.pathSegments.length != 2 ||
        uri.pathSegments[0] != 'product') {
      return null;
    }

    final id = int.tryParse(uri.pathSegments[1]);

    return id != null && id > 0 ? id : null;
  }

  static Future<Recipe?> resolve(Uri uri) async {
    final id = recipeId(uri);

    if (id == null) return null;

    final recipes = [...appData.allRecipes, ...MenuApi.cached()];

    for (final recipe in recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }

    if (id > MenuApi.idOffset) {
      try {
        return await MenuApi.fetchRecipe(id);
      } catch (_) {
        return null;
      }
    }

    return null;
  }
}
