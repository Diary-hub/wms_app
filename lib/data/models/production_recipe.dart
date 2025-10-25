import 'package:wms_app/data/models/item.dart';
import 'package:wms_app/data/models/recipe_component.dart';

class ProductionRecipe {
  final int id;
  final String name;
  final Item finishedGood;
  final List<RecipeComponent> components;

  ProductionRecipe({
    required this.id,
    required this.name,
    required this.finishedGood,
    required this.components,
  });
}
