import 'package:wms_app/data/models/item_type.dart';
import 'package:wms_app/data/models/quantity_type.dart';

class Item {
  final int id;
  final String name;
  final ItemType itemType;
  final QuantityType quantityType;
  final double availableQuantity;
  final double limitThreshold;
  final bool isFinishedGood;

  Item({
    required this.id,
    required this.name,
    required this.itemType,
    required this.quantityType,
    required this.availableQuantity,
    required this.limitThreshold,
    this.isFinishedGood = false,
  });

  // Factory to create an Item from JSON
  // This assumes the API will return nested objects for type/quantity
  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      name: json['name'],
      itemType: ItemType.fromJson(json['item_type']),
      quantityType: QuantityType.fromJson(json['quantity_type']),
      availableQuantity: (json['available_quantity'] as num).toDouble(),
      limitThreshold: (json['limit_threshold'] as num).toDouble(),
      isFinishedGood: json['is_finished_good'] ?? false,
    );
  }
}
