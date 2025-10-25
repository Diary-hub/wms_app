import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:wms_app/data/models/item.dart';
import 'package:wms_app/data/models/transaction.dart';
import 'package:intl/intl.dart';
import 'package:wms_app/features/items/cubit/items_cubit.dart'; // Import this
part 'transaction_state.dart';

class TransactionCubit extends Cubit<TransactionState> {
  // --- ADD THIS ---
  final ItemsCubit _itemsCubit;
  TransactionCubit(this._itemsCubit) : super(TransactionInitial());
  // --- END ADD ---

  // This function will be called from the UI
  Future<void> createTransaction({
    required Item item,
    required TransactionType type,
    required double quantity,
    required String personName, // <-- ADD THIS
    required DateTime date, // <-- ADD THIS
  }) async {
    emit(TransactionLoading());
    try {
      // --- MOCK API CALL ---
      // Here you would send the data to your backend API
      await Future.delayed(const Duration(seconds: 1));

      if (quantity <= 0) {
        throw Exception('Quantity must be greater than zero');
      }

      // On the backend, the item's `available_quantity` would be updated.
      // Since we are mocking, we'll just pretend it worked.
      // --- UPDATE THIS ---
      // In the real app, this API call would update the DB,
      // and this fetchItems() call would get the new quantity.
      _itemsCubit.fetchItems();
      // --- END UPDATE ---
      final typeString = type == TransactionType.import ? 'Import' : 'Export';
      emit(
        TransactionSuccess(
          '$typeString by $personName on ${DateFormat.yMd().format(date)} successful!',
        ),
      );
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  // Reset to initial state
  void reset() {
    emit(TransactionInitial());
  }
}
