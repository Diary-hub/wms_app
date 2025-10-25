import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:wms_app/data/models/item.dart';
import 'package:wms_app/data/models/transaction.dart';
import 'package:wms_app/data/models/user.dart';
import 'package:wms_app/data/models/item_type.dart';
import 'package:wms_app/data/models/quantity_type.dart';

part 'item_history_state.dart';

class ItemHistoryCubit extends Cubit<ItemHistoryState> {
  ItemHistoryCubit() : super(ItemHistoryInitial());

  // --- MOCK DATA ---
  final User _mockUser = User(id: 1, fullName: 'Admin User');
  final Item _mockItem = Item(
    id: 1001,
    name: 'M6 Bolt',
    itemType: ItemType(id: 1, name: 'Raw Material'),
    quantityType: QuantityType(id: 1, name: 'Pieces', abbreviation: 'pcs'),
    availableQuantity: 150,
    limitThreshold: 50,
  );

  late final List<Transaction> _masterHistoryList = [
    Transaction(
      id: 1,
      item: _mockItem,
      user: _mockUser,
      type: TransactionType.import,
      quantityChanged: 200,
      transactionDate: DateTime(2025, 10, 20),
    ),
    Transaction(
      id: 2,
      item: _mockItem,
      user: _mockUser,
      type: TransactionType.export,
      quantityChanged: -50,
      transactionDate: DateTime(2025, 10, 22),
    ),
    Transaction(
      id: 3,
      item: _mockItem,
      user: _mockUser,
      type: TransactionType.import,
      quantityChanged: 100,
      transactionDate: DateTime(2025, 10, 23),
    ),
    Transaction(
      id: 4,
      item: _mockItem,
      user: _mockUser,
      type: TransactionType.export,
      quantityChanged: -100,
      transactionDate: DateTime(2025, 10, 25),
    ),
  ];
  // --- END MOCK DATA ---

  Future<void> fetchHistory(String? itemId, [TransactionType? filterType]) async {
    emit(ItemHistoryLoading());
    try {
      // --- MOCK API CALL ---
      await Future.delayed(const Duration(milliseconds: 400));
      // In a real app, you'd pass the itemId and filter to the API
      // e.g., GET /api/transactions?itemId=$itemId&type=$filterType

      List<Transaction> filteredList;
      // --- UPDATE THIS LOGIC ---
      if (itemId == null) {
        // No item ID specified, so get all transactions
        filteredList = List.from(_masterHistoryList);
      } else {
        // Filter by item ID (we'll just use the mock list)
        // In a real app: GET /api/transactions?itemId=$itemId
        filteredList = _masterHistoryList.where((t) => t.item.id.toString() == itemId).toList();
      }

      if (filterType != null) {
        filteredList = filteredList.where((t) => t.type == filterType).toList();
      }
      // --- END UPDATE ---

      // We just return the mock list for any item ID
      emit(ItemHistoryLoaded(filteredList));
    } catch (e) {
      emit(ItemHistoryError('Failed to fetch history'));
    }
  }
}
