import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:wms_app/data/models/item_type.dart';
import 'package:wms_app/data/models/quantity_type.dart';
import 'package:wms_app/features/settings/cubit/settings_cubit.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    // When the page loads, tell the cubit to fetch the data
    context.read<SettingsCubit>().fetchSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ڕێکخستنەکان')),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          // 1. Loading State
          if (state is SettingsLoading || state is SettingsInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Error State
          if (state is SettingsError) {
            return Center(child: Text(state.error));
          }

          // 3. Loaded State
          if (state is SettingsLoaded) {
            // Use a responsive layout
            return LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 700) {
                  // Desktop: Side-by-side
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildItemTypesCard(state.itemTypes)),
                      Expanded(child: _buildQuantityTypesCard(state.quantityTypes)),
                    ],
                  );
                } else {
                  // Mobile: Stacked
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildItemTypesCard(state.itemTypes),
                        _buildQuantityTypesCard(state.quantityTypes),
                      ],
                    ),
                  );
                }
              },
            );
          }
          return Container(); // Fallback
        },
      ),
    );
  }

  // Card for Item Types
  Widget _buildItemTypesCard(List<ItemType> types) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              leading: Icon(PhosphorIcons.tag(), color: Theme.of(context).primaryColor),
              title: Text('جۆری کاڵاکان', style: Theme.of(context).textTheme.headlineSmall),
              trailing: IconButton(
                icon: const Icon(Icons.add_circle),
                color: Theme.of(context).primaryColor,
                onPressed: _showAddItemTypeDialog,
              ),
            ),
            const Divider(),
            ListView.builder(
              shrinkWrap: true,
              itemCount: types.length,
              itemBuilder: (context, index) {
                final type = types[index];
                return ListTile(
                  title: Text(type.name),
                  // We could add delete/edit buttons here
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Card for Quantity Types
  Widget _buildQuantityTypesCard(List<QuantityType> types) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              leading: Icon(PhosphorIcons.scales(), color: Theme.of(context).primaryColor),
              title: Text('جۆری بڕەکان', style: Theme.of(context).textTheme.headlineSmall),
              trailing: IconButton(
                icon: const Icon(Icons.add_circle),
                color: Theme.of(context).primaryColor,
                onPressed: _showAddQuantityTypeDialog,
              ),
            ),
            const Divider(),
            ListView.builder(
              shrinkWrap: true,
              itemCount: types.length,
              itemBuilder: (context, index) {
                final type = types[index];
                return ListTile(title: Text(type.name), trailing: Text('(${type.abbreviation})'));
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- Dialogs ---

  void _showAddItemTypeDialog() {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('زیادکردنی جۆری کاڵا'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Type Name (e.g., "Consumable")'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('لابردن')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  // Call the cubit function
                  context.read<SettingsCubit>().addItemType(nameController.text);
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('زیادکردن'),
            ),
          ],
        );
      },
    );
  }

  void _showAddQuantityTypeDialog() {
    final nameController = TextEditingController();
    final abbrController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('زیادکردنی جۆری بڕ'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Type Name (e.g., "Liters")'),
              ),
              TextField(
                controller: abbrController,
                decoration: const InputDecoration(labelText: 'کورتە (e.g., "L")'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('لابردن')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && abbrController.text.isNotEmpty) {
                  // Call the cubit function
                  context.read<SettingsCubit>().addQuantityType(
                    nameController.text,
                    abbrController.text,
                  );
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('زایدکردن'),
            ),
          ],
        );
      },
    );
  }
}
