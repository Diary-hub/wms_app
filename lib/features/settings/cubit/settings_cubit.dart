import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:wms_app/data/models/item_type.dart';
import 'package:wms_app/data/models/quantity_type.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(SettingsInitial());

  // Mock data lists
  final List<ItemType> _itemTypes = [
    ItemType(id: 1, name: 'Raw Material'),
    ItemType(id: 2, name: 'Finished Good'),
    ItemType(id: 3, name: 'Consumable'),
  ];

  final List<QuantityType> _quantityTypes = [
    QuantityType(id: 1, name: 'Pieces', abbreviation: 'pcs'),
    QuantityType(id: 2, name: 'Kilograms', abbreviation: 'kg'),
    QuantityType(id: 3, name: 'Box', abbreviation: 'box'),
  ];

  int _nextItemTypeId = 4;
  int _nextQtyTypeId = 4;

  // Fetch all settings
  Future<void> fetchSettings() async {
    emit(SettingsLoading());
    try {
      // --- MOCK API CALL ---
      await Future.delayed(const Duration(milliseconds: 500));
      // ---

      emit(
        SettingsLoaded(itemTypes: List.from(_itemTypes), quantityTypes: List.from(_quantityTypes)),
      );
    } catch (e) {
      emit(SettingsError('Failed to fetch settings'));
    }
  }

  // Add a new item type
  Future<void> addItemType(String name) async {
    try {
      // --- MOCK API CALL ---
      await Future.delayed(const Duration(milliseconds: 200));
      final newItemType = ItemType(id: _nextItemTypeId++, name: name);
      _itemTypes.add(newItemType);
      // ---

      // Re-emit the loaded state with the new list
      emit(
        SettingsLoaded(itemTypes: List.from(_itemTypes), quantityTypes: List.from(_quantityTypes)),
      );
    } catch (e) {
      emit(SettingsError('Failed to add item type'));
    }
  }

  // Add a new quantity type
  Future<void> addQuantityType(String name, String abbreviation) async {
    try {
      // --- MOCK API CALL ---
      await Future.delayed(const Duration(milliseconds: 200));
      final newQtyType = QuantityType(id: _nextQtyTypeId++, name: name, abbreviation: abbreviation);
      _quantityTypes.add(newQtyType);
      // ---

      // Re-emit the loaded state with the new list
      emit(
        SettingsLoaded(itemTypes: List.from(_itemTypes), quantityTypes: List.from(_quantityTypes)),
      );
    } catch (e) {
      emit(SettingsError('Failed to add quantity type'));
    }
  }
}
