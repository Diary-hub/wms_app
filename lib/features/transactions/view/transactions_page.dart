import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:wms_app/core/widgets/custom_button.dart';
import 'package:wms_app/data/models/item.dart';
import 'package:wms_app/data/models/transaction.dart';
import 'package:wms_app/features/items/cubit/items_cubit.dart';
import 'package:wms_app/features/transactions/cubit/transaction_cubit.dart';

// Enum to control which items the dropdown shows
enum ItemFilter { all, finishedGoodsOnly }

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this); // <-- CHANGED TO 3
    context.read<ItemsCubit>().fetchItems();
    context.read<TransactionCubit>().reset();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مامەڵەکان'),
        bottom: TabBar(
          labelColor: Colors.yellow,
          unselectedLabelColor: Colors.white,
          indicatorColor: Colors.orange,
          controller: _tabController,
          tabs: [
            Tab(text: 'هاتوو', icon: Icon(PhosphorIcons.arrowCircleDown())),
            Tab(text: 'ڕۆشتوو', icon: Icon(PhosphorIcons.arrowCircleUp())),
            Tab(text: 'ڕۆشتوو لە بەرهەم', icon: Icon(PhosphorIcons.rocket())), // <-- NEW TAB
          ],
        ),
      ),
      body: BlocListener<TransactionCubit, TransactionState>(
        listener: (context, state) {
          if (state is TransactionSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.green));
            // After success, refresh the item list
            context.read<ItemsCubit>().fetchItems();
          } else if (state is TransactionError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error), backgroundColor: Colors.red));
          }
        },
        child: TabBarView(
          controller: _tabController,
          children: [
            // --- IMPORT TAB ---
            _TransactionForm(
              key: const ValueKey('import'),
              type: TransactionType.import,
              filter: ItemFilter.all, // Imports can be for any item
            ),
            // --- STOCK EXPORT TAB ---
            _TransactionForm(
              key: const ValueKey('export_stock'),
              type: TransactionType.export,
              filter: ItemFilter.all, // Exports can be for any item
            ),
            // --- PRODUCT EXPORT TAB ---
            _TransactionForm(
              key: const ValueKey('export_product'),
              type: TransactionType.export,
              filter: ItemFilter.finishedGoodsOnly, // <-- NEW FILTER
            ),
          ],
        ),
      ),
    );
  }
}

// --- Reusable Form Widget ---
class _TransactionForm extends StatefulWidget {
  final TransactionType type;
  final ItemFilter filter; // <-- NEW PARAMETER

  const _TransactionForm({super.key, required this.type, required this.filter});

  @override
  State<_TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<_TransactionForm> {
  final _quantityController = TextEditingController();
  final _personController = TextEditingController(); // <-- NEW
  final _dateController = TextEditingController(); // <-- NEW
  Item? _selectedItem;
  DateTime _selectedDate = DateTime.now(); // <-- NEW

  @override
  void initState() {
    super.initState();
    // Set initial date
    _selectedDate = DateTime.now();
    _dateController.text = DateFormat.yMd().format(_selectedDate);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _personController.dispose(); // <-- NEW
    _dateController.dispose(); // <-- NEW
    super.dispose();
  }

  // --- NEW DATE PICKER FUNCTION ---
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat.yMd().format(_selectedDate);
      });
    }
  }

  void _submitTransaction() {
    final quantity = double.tryParse(_quantityController.text);
    final personName = _personController.text; // <-- NEW

    if (_selectedItem == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an item'), backgroundColor: Colors.orange),
      );
      return;
    }
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid quantity'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    // --- NEW VALIDATION ---
    if (personName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the person\'s name'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    // --- END NEW VALIDATION ---

    context.read<TransactionCubit>().createTransaction(
      item: _selectedItem!,
      type: widget.type,
      quantity: quantity,
      personName: personName, // <-- NEW
      date: _selectedDate, // <-- NEW
    );

    // Clear fields
    _quantityController.clear();
    _personController.clear(); // <-- NEW
    setState(() {
      _selectedItem = null;
      _selectedDate = DateTime.now();
      _dateController.text = DateFormat.yMd().format(_selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isImport = widget.type == TransactionType.import;
    final cubitState = context.watch<TransactionCubit>().state;
    final bool isLoading = cubitState is TransactionLoading;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // --- ITEM DROPDOWN ---
                BlocBuilder<ItemsCubit, ItemsState>(
                  builder: (context, state) {
                    if (state is ItemsLoaded) {
                      // --- FILTER LOGIC ---
                      List<Item> itemsToShow;
                      if (widget.filter == ItemFilter.finishedGoodsOnly) {
                        itemsToShow = state.items.where((i) => i.isFinishedGood).toList();
                      } else {
                        itemsToShow = state.items;
                      }
                      // --- END FILTER LOGIC ---

                      return DropdownButtonFormField<Item>(
                        value: _selectedItem,
                        hint: const Text('کاڵا هەڵبژێرە...'),
                        isExpanded: true,
                        items:
                            itemsToShow.map((item) {
                              // <-- Use filtered list
                              return DropdownMenuItem(value: item, child: Text(item.name));
                            }).toList(),
                        onChanged:
                            isLoading
                                ? null
                                : (item) {
                                  setState(() {
                                    _selectedItem = item;
                                  });
                                },
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
                const SizedBox(height: 16),

                // --- QUANTITY FIELD ---
                TextField(
                  // ... (This widget is unchanged)
                  controller: _quantityController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'بڕ',
                    prefixIcon: Icon(PhosphorIcons.stack()),
                  ),
                  enabled: !isLoading,
                ),

                const SizedBox(height: 16),

                // --- NEW PERSON FIELD ---
                TextField(
                  controller: _personController,
                  decoration: InputDecoration(
                    labelText: isImport ? 'هاتووە لە لایەن' : 'ڕۆشتووە لە لایەن',
                    prefixIcon: Icon(PhosphorIcons.user()),
                  ),
                  enabled: !isLoading,
                ),
                const SizedBox(height: 16),

                // --- NEW DATE FIELD ---
                TextField(
                  controller: _dateController,
                  decoration: InputDecoration(
                    labelText: 'بەرواری مامەڵە',
                    prefixIcon: Icon(PhosphorIcons.calendar()),
                  ),
                  readOnly: true, // Makes it uneditable
                  onTap: () => _selectDate(context), // Shows picker on tap
                  enabled: !isLoading,
                ),

                const SizedBox(height: 24),

                // --- SUBMIT BUTTON ---
                CustomButton(
                  // ... (This widget is unchanged)
                  text: isImport ? 'دڵنیای هاتن' : 'دڵنیای ڕۆشتن',
                  onPressed: _submitTransaction,
                  isLoading: isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
