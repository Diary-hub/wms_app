import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:wms_app/core/widgets/custom_button.dart';
import 'package:wms_app/data/models/item_type.dart';
import 'package:wms_app/data/models/quantity_type.dart';
import 'package:wms_app/features/items/cubit/items_cubit.dart';
import 'package:wms_app/features/settings/cubit/settings_cubit.dart';

class AddItemPage extends StatefulWidget {
  const AddItemPage({super.key});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '0.0');
  final _thresholdController = TextEditingController(text: '15.0');

  ItemType? _selectedItemType;
  QuantityType? _selectedQuantityType;

  @override
  void initState() {
    super.initState();
    // We need the dropdown data from the SettingsCubit
    context.read<SettingsCubit>().fetchSettings();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  void _saveItem() {
    final name = _nameController.text;
    final qty = double.tryParse(_quantityController.text);
    final threshold = double.tryParse(_thresholdController.text);

    // --- VALIDATION ---
    if (name.isEmpty) {
      _showError('Please enter an item name');
      return;
    }
    if (_selectedItemType == null) {
      _showError('Please select an item type');
      return;
    }
    if (_selectedQuantityType == null) {
      _showError('Please select a quantity type (unit)');
      return;
    }
    if (qty == null) {
      _showError('Please enter a valid initial quantity');
      return;
    }
    if (threshold == null) {
      _showError('Please enter a valid limit threshold');
      return;
    }
    // --- END VALIDATION ---

    context.read<ItemsCubit>().addItem(
      name: name,
      itemType: _selectedItemType!,
      quantityType: _selectedQuantityType!,
      initialQuantity: qty,
      limitThreshold: threshold,
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.orange));
  }

  @override
  Widget build(BuildContext context) {
    // Watch the ItemsCubit state to show loading on the button
    final itemsState = context.watch<ItemsCubit>().state;
    final bool isLoading = itemsState is ItemAdding;

    return BlocListener<ItemsCubit, ItemsState>(
      listener: (context, state) {
        if (state is ItemAddSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item added successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          context.pop(); // Go back to the items list page
        } else if (state is ItemsError) {
          _showError(state.error); // Show error from cubit
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('زێدکردنی کاڵا')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // --- Item Name ---
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'ناوی کاڵا',
                          prefixIcon: Icon(PhosphorIcons.package()),
                        ),
                        enabled: !isLoading,
                      ),
                      const SizedBox(height: 16),

                      // --- Dropdowns (from SettingsCubit) ---
                      BlocBuilder<SettingsCubit, SettingsState>(
                        builder: (context, state) {
                          if (state is SettingsLoaded) {
                            return Column(
                              children: [
                                // --- Item Type Dropdown ---
                                DropdownButtonFormField<ItemType>(
                                  value: _selectedItemType,
                                  hint: const Text('جۆر کاڵا هەڵبژێرە...'),
                                  isExpanded: true,
                                  items:
                                      state.itemTypes
                                          .map(
                                            (type) => DropdownMenuItem(
                                              value: type,
                                              child: Text(type.name),
                                            ),
                                          )
                                          .toList(),
                                  onChanged:
                                      isLoading
                                          ? null
                                          : (val) => setState(() => _selectedItemType = val),
                                ),
                                const SizedBox(height: 16),
                                // --- Quantity Type Dropdown ---
                                DropdownButtonFormField<QuantityType>(
                                  value: _selectedQuantityType,
                                  hint: const Text('جۆری بڕ هەڵبژێرە...'),
                                  isExpanded: true,
                                  items:
                                      state.quantityTypes
                                          .map(
                                            (type) => DropdownMenuItem(
                                              value: type,
                                              child: Text('${type.name} (${type.abbreviation})'),
                                            ),
                                          )
                                          .toList(),
                                  onChanged:
                                      isLoading
                                          ? null
                                          : (val) => setState(() => _selectedQuantityType = val),
                                ),
                              ],
                            );
                          }
                          // Show loading while fetching types
                          return const Center(child: CircularProgressIndicator());
                        },
                      ),
                      const SizedBox(height: 16),

                      // --- Initial Quantity ---
                      TextField(
                        controller: _quantityController,
                        decoration: InputDecoration(
                          labelText: 'بڕی سەرەتا',
                          prefixIcon: Icon(PhosphorIcons.stack()),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        enabled: !isLoading,
                      ),
                      const SizedBox(height: 16),

                      // --- Low Stock Threshold ---
                      TextField(
                        controller: _thresholdController,
                        decoration: InputDecoration(
                          labelText: 'کەمی ئاگاداری',
                          prefixIcon: Icon(PhosphorIcons.warning()),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        enabled: !isLoading,
                      ),
                      const SizedBox(height: 24),

                      // --- Save Button ---
                      CustomButton(
                        text: 'زیادکردنی کاڵا',
                        onPressed: _saveItem,
                        isLoading: isLoading,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
