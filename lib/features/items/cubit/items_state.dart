part of 'items_cubit.dart';

@immutable
abstract class ItemsState {}

class ItemsInitial extends ItemsState {}

class ItemsLoading extends ItemsState {}

// State for when the "Save" button is pressed
class ItemAdding extends ItemsState {}

// State for when the item is saved successfully
class ItemAddSuccess extends ItemsState {}

class ItemsLoaded extends ItemsState {
  final List<Item> items;
  ItemsLoaded(this.items);
}

class ItemsError extends ItemsState {
  final String error;
  ItemsError(this.error);
}
