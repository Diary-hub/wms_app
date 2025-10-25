part of 'settings_cubit.dart';

@immutable
abstract class SettingsState {}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final List<ItemType> itemTypes;
  final List<QuantityType> quantityTypes;

  SettingsLoaded({required this.itemTypes, required this.quantityTypes});
}

class SettingsError extends SettingsState {
  final String error;
  SettingsError(this.error);
}
