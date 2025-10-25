import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:wms_app/core/theme/app_theme.dart';
import 'package:wms_app/data/models/transaction.dart';
import 'package:wms_app/features/transactions/cubit_history/item_history_cubit.dart';

class SummaryPage extends StatefulWidget {
  const SummaryPage({super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  final _filterSelection = [true, false, false];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData([TransactionType? filter]) {
    // --- THIS IS THE KEY ---
    // We pass NULL for the itemId to get ALL transactions
    context.read<ItemHistoryCubit>().fetchHistory(null, filter);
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
      appBar: AppBar(title: const Text('کۆی پوختی مامەڵەکان')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ToggleButtons(
              isSelected: _filterSelection,
              onPressed: _onFilterChanged,
              borderRadius: BorderRadius.circular(8),
              children: const [
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('هەموو')),
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('هاتوو')),
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('ڕۆشتوو')),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<ItemHistoryCubit, ItemHistoryState>(
              builder: (context, state) {
                if (state is ItemHistoryLoading || state is ItemHistoryInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ItemHistoryError) {
                  return Center(child: Text(state.error));
                }
                if (state is ItemHistoryLoaded) {
                  if (state.transactions.isEmpty) {
                    return const Center(child: Text('هیچ مامەڵەیەک نەدۆزرایەوە.'));
                  }

                  // We re-use the same list from the history page
                  return ListView.builder(
                    itemCount: state.transactions.length,
                    itemBuilder: (context, index) {
                      final transaction = state.transactions[index];
                      final isImport = transaction.type == TransactionType.import;

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: Icon(
                            isImport
                                ? PhosphorIcons.arrowCircleUp()
                                : PhosphorIcons.arrowCircleDown(),
                            color: isImport ? AppTheme.importColor : AppTheme.exportColor,
                            size: 40,
                          ),
                          // --- SHOW ITEM NAME ---
                          title: Text(
                            '${transaction.item.name} (${isImport ? 'هاتوو' : 'ڕۆشتوو'})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Qty: ${transaction.quantityChanged.abs()} | لە لایەن: ${transaction.user.fullName}',
                          ),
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
