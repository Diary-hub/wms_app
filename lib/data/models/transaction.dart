import 'package:wms_app/data/models/item.dart';
import 'package:wms_app/data/models/user.dart';

// We use an enum for the transaction type
enum TransactionType { import, export, productionIn, productionOut }

class Transaction {
  final int id;
  final Item item;
  final User user;
  final TransactionType type;
  final double quantityChanged;
  final DateTime transactionDate;

  Transaction({
    required this.id,
    required this.item,
    required this.user,
    required this.type,
    required this.quantityChanged,
    required this.transactionDate,
  });

  // Helper to convert string from API to our enum
  static TransactionType _typeFromString(String type) {
    switch (type.toLowerCase()) {
      case 'import':
        return TransactionType.import;
      case 'export':
        return TransactionType.export;
      default:
        return TransactionType.import; // Fallback
    }
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      item: Item.fromJson(json['item']),
      user: User.fromJson(json['user']),
      type: _typeFromString(json['type']),
      quantityChanged: (json['quantity_changed'] as num).toDouble(),
      transactionDate: DateTime.parse(json['transaction_date']),
    );
  }
}
