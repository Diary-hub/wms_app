import 'package:wms_app/data/models/item.dart';

class RecipeComponent {
  final Item rawMaterial;
  final double quantityRequired;

  RecipeComponent({required this.rawMaterial, required this.quantityRequired});

  // We don't need fromJson for this mock
}
