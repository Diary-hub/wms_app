part of 'production_cubit.dart';

@immutable
abstract class ProductionState {}

class ProductionInitial extends ProductionState {}

// For fetching the list of recipes
class ProductionLoading extends ProductionState {}

class ProductionLoaded extends ProductionState {
  final List<ProductionRecipe> recipes;
  ProductionLoaded(this.recipes);
}

class ProductionError extends ProductionState {
  final String error;
  ProductionError(this.error);
}

// For executing a production run
class ProductionRunLoading extends ProductionState {}

class ProductionRunSuccess extends ProductionState {
  final String message;
  ProductionRunSuccess(this.message);
}

class ProductionRunError extends ProductionState {
  final String error;
  ProductionRunError(this.error);
}
