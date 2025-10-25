import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:wms_app/data/models/item.dart';
import 'package:wms_app/data/models/item_type.dart';
import 'package:wms_app/data/models/quantity_type.dart';
import 'package:wms_app/data/models/item_type.dart';
import 'package:wms_app/data/models/quantity_type.dart';
part 'items_state.dart';

class ItemsCubit extends Cubit<ItemsState> {
  ItemsCubit() : super(ItemsInitial());

  // --- MOCK DATA ---
  // We'll use the types we created in Step 4
  final ItemType _rawMaterial = ItemType(id: 1, name: 'Raw Material');
  final ItemType _finishedGood = ItemType(id: 2, name: 'Finished Good');

  final QuantityType _pcs = QuantityType(id: 1, name: 'Pieces', abbreviation: 'pcs');
  final QuantityType _kg = QuantityType(id: 2, name: 'Kilograms', abbreviation: 'kg');

  late final List<Item> _masterItemList = [
    Item(
      id: 1001,
      name: 'M6 Bolt',
      itemType: _rawMaterial,
      quantityType: _pcs,
      availableQuantity: 150.0,
      limitThreshold: 50.0,
      isFinishedGood: false,
    ),
    Item(
      id: 1002,
      name: 'Sheet Metal (1x1m)',
      itemType: _rawMaterial,
      quantityType: _pcs,
      availableQuantity: 45.0,
      limitThreshold: 30.0,
      isFinishedGood: false,
    ),
    Item(
      id: 1003,
      name: 'Red Paint',
      itemType: _rawMaterial,
      quantityType: _kg,
      availableQuantity: 25.5,
      limitThreshold: 20.0,
      isFinishedGood: false,
    ),
    // --- THIS IS THE ALERT ITEM ---
    Item(
      id: 1004,
      name: 'M8 Nut',
      itemType: _rawMaterial,
      quantityType: _pcs,
      availableQuantity: 18.0,
      limitThreshold: 20.0,
      isFinishedGood: false,
    ),
    // -----------------------------
    Item(
      id: 2001,
      name: 'Product A-12',
      itemType: _finishedGood,
      quantityType: _pcs,
      availableQuantity: 100.0,
      limitThreshold: 10.0,
      isFinishedGood: true,
    ),
    Item(
      id: 2002,
      name: 'Product B-08',
      itemType: _finishedGood,
      quantityType: _pcs,
      availableQuantity: 75.0,
      limitThreshold: 10.0,
      isFinishedGood: true,
    ),
  ];
  // --- END MOCK DATA ---

  Future<void> fetchItems([String? searchQuery]) async {
    emit(ItemsLoading());
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 300));

      List<Item> items;
      if (searchQuery == null || searchQuery.isEmpty) {
        // No search, return all items
        items = List.from(_masterItemList);
      } else {
        // Filter by name
        final query = searchQuery.toLowerCase();
        items = _masterItemList.where((item) => item.name.toLowerCase().contains(query)).toList();
      }

      emit(ItemsLoaded(items));
    } catch (e) {
      emit(ItemsError('Failed to fetch items'));
    }
  }

  Future<void> addItem({
    required String name,
    required ItemType itemType,
    required QuantityType quantityType,
    required double initialQuantity,
    required double limitThreshold,
  }) async {
    emit(ItemAdding()); // Emit loading state
    try {
      // --- MOCK API CALL ---
      await Future.delayed(const Duration(seconds: 1));

      // Create a new mock item
      final newItem = Item(
        id: _masterItemList.length + 3000, // new mock ID
        name: name,
        itemType: itemType,
        quantityType: quantityType,
        availableQuantity: initialQuantity,
        limitThreshold: limitThreshold,
        // Automatically set if it's a finished good based on type name
        isFinishedGood: itemType.name.toLowerCase().contains('finished'),
      );

      _masterItemList.add(newItem);

      emit(ItemAddSuccess()); // Emit success

      // Finally, emit the updated list so the main page refreshes
      emit(ItemsLoaded(List.from(_masterItemList)));
    } catch (e) {
      emit(ItemsError('Failed to add item: $e'));
    }
  }
}
