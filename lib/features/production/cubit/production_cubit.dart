import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:wms_app/data/models/item.dart';
import 'package:wms_app/data/models/production_recipe.dart';
import 'package:wms_app/data/models/recipe_component.dart';
import 'package:wms_app/features/items/cubit/items_cubit.dart';
// --- MOCK DATA IMPORTS ---
import 'package:intl/intl.dart'; // <-- ADD THIS
import 'package:wms_app/data/models/item_type.dart';
import 'package:wms_app/data/models/quantity_type.dart';

part 'production_state.dart';

class ProductionCubit extends Cubit<ProductionState> {
  // We need ItemsCubit to refresh the list after production
  final ItemsCubit _itemsCubit;

  ProductionCubit(this._itemsCubit) : super(ProductionInitial());

  late List<ProductionRecipe> _masterRecipeList;

  // --- MOCK DATA ---
  void _generateMockData() {
    // We use the same mock items from ItemsCubit
    final ItemType rawMaterial = ItemType(id: 1, name: 'Raw Material');
    final ItemType finishedGood = ItemType(id: 2, name: 'Finished Good');
    final QuantityType pcs = QuantityType(id: 1, name: 'Pieces', abbreviation: 'pcs');

    final Item m6Bolt = Item(
      id: 1001,
      name: 'M6 Bolt',
      itemType: rawMaterial,
      quantityType: pcs,
      availableQuantity: 150.0,
      limitThreshold: 50.0,
    );
    final Item sheetMetal = Item(
      id: 1002,
      name: 'Sheet Metal (1x1m)',
      itemType: rawMaterial,
      quantityType: pcs,
      availableQuantity: 45.0,
      limitThreshold: 30.0,
    );
    final Item productA12 = Item(
      id: 2001,
      name: 'Product A-12',
      itemType: finishedGood,
      quantityType: pcs,
      availableQuantity: 100.0,
      limitThreshold: 10.0,
    );

    _masterRecipeList = [
      ProductionRecipe(
        id: 1,
        name: 'Product A-12 Assembly',
        finishedGood: productA12,
        components: [
          RecipeComponent(rawMaterial: m6Bolt, quantityRequired: 4),
          RecipeComponent(rawMaterial: sheetMetal, quantityRequired: 1),
        ],
      ),
    ];
  }
  // --- END MOCK DATA ---

  Future<void> fetchRecipes() async {
    emit(ProductionLoading());
    try {
      _generateMockData(); // Create the mock data
      await Future.delayed(const Duration(milliseconds: 300));
      emit(ProductionLoaded(_masterRecipeList));
    } catch (e) {
      emit(ProductionError('Failed to load recipes'));
    }
  }

  Future<void> createRecipe({
    required String recipeName,
    required Item finishedGood,
    required List<RecipeComponent> components,
  }) async {
    // Show a loading spinner
    emit(ProductionRunLoading());
    try {
      // --- MOCK API CALL ---
      await Future.delayed(const Duration(seconds: 1));

      final newRecipe = ProductionRecipe(
        id: _masterRecipeList.length + 10, // mock new ID
        name: recipeName,
        finishedGood: finishedGood,
        components: components,
      );

      _masterRecipeList.add(newRecipe);

      emit(ProductionRunSuccess('Recipe "$recipeName" created!'));

      // Go back to the loaded state with the new recipe
      emit(ProductionLoaded(_masterRecipeList));
    } catch (e) {
      emit(ProductionRunError('Failed to create recipe: $e'));
    }
  }

  Future<void> executeProductionRun({
    required ProductionRecipe recipe,
    required double quantity,
    required String personName, // <-- ADD THIS
    required DateTime date, // <-- ADD THIS
  }) async {
    // We emit ProductionRunLoading *from* the current loaded state
    final currentState = state;
    emit(ProductionRunLoading());
    try {
      // --- MOCK API CALL ---
      await Future.delayed(const Duration(seconds: 2));
      if (quantity <= 0) {
        throw Exception('Quantity must be positive');
      }
      // --- NEW VALIDATION ---
      if (personName.isEmpty) {
        throw Exception('Person name cannot be empty');
      }

      // In a real API, this call would:
      // 1. Check if enough raw materials are available
      // 2. Create 'production_out' transactions for components
      // 3. Create a 'production_in' transaction for the finished good
      // 4. Update all item quantities in the database

      emit(
        ProductionRunSuccess(
          'Produced $quantity of ${recipe.finishedGood.name} by $personName on ${DateFormat.yMd().format(date)}',
        ),
      );
      // --- CRUCIAL ---
      // Refresh the main item list
      _itemsCubit.fetchItems();
    } catch (e) {
      emit(ProductionRunError(e.toString()));
    } finally {
      // After success or error, return to the loaded state
      if (currentState is ProductionLoaded) {
        emit(ProductionLoaded(currentState.recipes));
      } else {
        fetchRecipes(); // Refetch if something went wrong
      }
    }
  }
}
