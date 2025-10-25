import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:wms_app/core/theme/app_theme.dart';
import 'package:wms_app/data/models/transaction.dart';
import 'package:wms_app/features/transactions/cubit_history/item_history_cubit.dart';

class ItemHistoryPage extends StatefulWidget {
  final String itemId;
  const ItemHistoryPage({super.key, required this.itemId});

  @override
  State<ItemHistoryPage> createState() => _ItemHistoryPageState();
}

class _ItemHistoryPageState extends State<ItemHistoryPage> {
  // 0 = All, 1 = Import, 2 = Export
  final _filterSelection = [true, false, false];

  @override
  void initState() {
    super.initState();
    // Fetch initial history
    _fetchData();
  }

  void _fetchData([TransactionType? filter]) {
    context.read<ItemHistoryCubit>().fetchHistory(widget.itemId, filter);
  }

  void _onFilterChanged(int index) {
    setState(() {
      for (int i = 0; i < _filterSelection.length; i++) {
        _filterSelection[i] = i == index;
      }
    });

    TransactionType? filter;
    if (index == 1) filter = TransactionType.import;
    if (index == 2) filter = TransactionType.export;

    _fetchData(filter);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('مێژووی مامەڵەی #${widget.itemId}')),
      body: Column(
        children: [
          // --- 1. FILTER CONTROLS ---
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ToggleButtons(
              isSelected: _filterSelection,
              onPressed: _onFilterChanged,
              borderRadius: BorderRadius.circular(8),
              children: const [
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('All')),
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Import')),
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Export')),
              ],
            ),
          ),

          // --- 2. HISTORY LIST ---
          Expanded(
            child: BlocBuilder<ItemHistoryCubit, ItemHistoryState>(
              builder: (context, state) {
                // --- LOADING ---
                if (state is ItemHistoryLoading || state is ItemHistoryInitial) {
                  return const Center(child: CircularProgressIndicator());
                }

                // --- ERROR ---
                if (state is ItemHistoryError) {
                  return Center(
                    child: Text(state.error, style: const TextStyle(color: Colors.red)),
                  );
                }

                // --- LOADED ---
                if (state is ItemHistoryLoaded) {
                  if (state.transactions.isEmpty) {
                    return const Center(child: Text('هیچ مامەڵەیەک نەبوو.'));
                  }

                  return ListView.builder(
                    itemCount: state.transactions.length,
                    itemBuilder: (context, index) {
                      final transaction = state.transactions[index];
                      final isImport = transaction.type == TransactionType.import;

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          // --- THE GREEN/RED ICON ---
                          leading: Icon(
                            isImport
                                ? PhosphorIcons.arrowCircleUp()
                                : PhosphorIcons.arrowCircleDown(),
                            color: isImport ? AppTheme.importColor : AppTheme.exportColor,
                            size: 40,
                          ),
                          title: Text(
                            '${isImport ? 'هاتوو' : 'ڕۆشتوو'}: ${transaction.quantityChanged.abs()} ${transaction.item.quantityType.abbreviation}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('لەلایەن: ${transaction.user.fullName}'),
                          trailing: Text(
                            DateFormat.yMd().add_jm().format(transaction.transactionDate),
                          ),
                        ),
                      );
                    },
                  );
                }
                return Container();
              },
            ),
          ),
        ],
      ),
    );
  }
}
