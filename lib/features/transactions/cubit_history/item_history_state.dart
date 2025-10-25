part of 'item_history_cubit.dart';

@immutable
abstract class ItemHistoryState {}

class ItemHistoryInitial extends ItemHistoryState {}

class ItemHistoryLoading extends ItemHistoryState {}

class ItemHistoryLoaded extends ItemHistoryState {
  final List<Transaction> transactions;
  ItemHistoryLoaded(this.transactions);
}

class ItemHistoryError extends ItemHistoryState {
  final String error;
  ItemHistoryError(this.error);
}
