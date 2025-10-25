import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:wms_app/core/theme/app_theme.dart';
import 'package:wms_app/data/models/item.dart';
import 'package:wms_app/features/items/cubit/items_cubit.dart';
import 'package:go_router/go_router.dart';

class ItemsPage extends StatefulWidget {
  const ItemsPage({super.key});

  @override
  State<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends State<ItemsPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Fetch initial list
    context.read<ItemsCubit>().fetchItems();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    // Re-fetch the list with the search query
    context.read<ItemsCubit>().fetchItems(query);
  }

  void _onItemLongPress(Item item) {
    // Navigate to the history page
    context.go('/items/${item.id}/history');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- ADD THIS BUTTON ---
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to the new page
          context.go('/items/add-new');
        },
        child: Icon(PhosphorIcons.plus()),
      ),
      // --- END ADD ---
      appBar: AppBar(title: const Text('کۆگا')),
      body: Column(
        children: [
          // --- 1. SEARCH BAR ---
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                labelText: 'گەران بە ناو',
                prefixIcon: Icon(PhosphorIcons.magnifyingGlass()),
              ),
            ),
          ),

          // --- 2. DATA LIST/TABLE ---
          Expanded(
            child: BlocBuilder<ItemsCubit, ItemsState>(
              builder: (context, state) {
                // --- LOADING ---
                if (state is ItemsLoading || state is ItemsInitial) {
                  return const Center(child: CircularProgressIndicator());
                }

                // --- ERROR ---
                if (state is ItemsError) {
                  return Center(
                    child: Text(state.error, style: const TextStyle(color: Colors.red)),
                  );
                }

                // --- LOADED ---
                if (state is ItemsLoaded) {
                  if (state.items.isEmpty) {
                    return const Center(child: Text('هیچ کاڵایەک نەبوو.'));
                  }

                  // Use a responsive layout
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 650) {
                        // --- MOBILE VIEW (List) ---
                        return _buildItemsList(state.items);
                      } else {
                        // --- DESKTOP VIEW (Table) ---
                        return _buildItemsDataTable(state.items);
                      }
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

  // --- WIDGET FOR DESKTOP DATA TABLE ---
  Widget _buildItemsDataTable(List<Item> items) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('ئایدی')),
          DataColumn(label: Text('ناو')),
          DataColumn(label: Text('جۆر')),
          DataColumn(label: Text('بڕ')),
          DataColumn(label: Text('جۆری بڕ')),
          DataColumn(label: Text('کەمی ئاگاداری')),
        ],
        rows:
            items.map((item) {
              // *** THIS IS THE ALERT LOGIC ***
              final bool isLowStock = item.availableQuantity < item.limitThreshold;

              return DataRow(
                // Set row color based on alert
                color: WidgetStateProperty.resolveWith((states) {
                  return isLowStock ? AppTheme.alertColor.withOpacity(0.3) : null;
                }),
                onLongPress: () => _onItemLongPress(item),
                cells: [
                  DataCell(Text(item.id.toString())),
                  DataCell(Text(item.name)),
                  DataCell(Text(item.itemType.name)),
                  DataCell(
                    Text(
                      item.availableQuantity.toString(),
                      style: isLowStock ? const TextStyle(fontWeight: FontWeight.bold) : null,
                    ),
                  ),
                  DataCell(Text(item.quantityType.abbreviation)),
                  DataCell(Text(item.limitThreshold.toString())),
                ],
              );
            }).toList(),
      ),
    );
  }

  // --- WIDGET FOR MOBILE LIST VIEW ---
  Widget _buildItemsList(List<Item> items) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        // *** THIS IS THE ALERT LOGIC ***
        final bool isLowStock = item.availableQuantity < item.limitThreshold;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          // Set tile color based on alert
          color: isLowStock ? AppTheme.alertColor.withOpacity(0.3) : null,
          child: ListTile(
            onLongPress: () => _onItemLongPress(item),
            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Type: ${item.itemType.name}'),
            trailing: Text(
              '${item.availableQuantity} ${item.quantityType.abbreviation}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      },
    );
  }
}
