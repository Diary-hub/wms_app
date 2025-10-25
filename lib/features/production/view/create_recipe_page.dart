import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:wms_app/core/widgets/custom_button.dart';
import 'package:wms_app/data/models/item.dart';
import 'package:wms_app/data/models/recipe_component.dart';
import 'package:wms_app/features/items/cubit/items_cubit.dart';
import 'package:wms_app/features/production/cubit/production_cubit.dart';

class CreateRecipePage extends StatefulWidget {
  const CreateRecipePage({super.key});

  @override
  State<CreateRecipePage> createState() => _CreateRecipePageState();
}

class _CreateRecipePageState extends State<CreateRecipePage> {
  final _recipeNameController = TextEditingController();
  Item? _selectedFinishedGood;
  final List<RecipeComponent> _components = [];

  // For the "Add Material" dialog
  Item? _selectedRawMaterial;
  final _materialQtyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ItemsCubit>().fetchItems(); // Ensure items are loaded
  }

  @override
  void dispose() {
    _recipeNameController.dispose();
    _materialQtyController.dispose();
    super.dispose();
  }

  void _addMaterial() {
    final qty = double.tryParse(_materialQtyController.text);
    if (_selectedRawMaterial != null && qty != null && qty > 0) {
      setState(() {
        _components.add(RecipeComponent(rawMaterial: _selectedRawMaterial!, quantityRequired: qty));
      });
      _materialQtyController.clear();
      _selectedRawMaterial = null;
      Navigator.pop(context); // Close the dialog
    }
  }

  void _showAddMaterialDialog(List<Item> rawMaterials) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        // Use StatefulBuilder to manage the dialog's local state
        return StatefulBuilder(
          builder: (stfContext, stfSetState) {
            return AlertDialog(
              title: const Text('زیادکردنی ماددەی تازە'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Item>(
                    value: _selectedRawMaterial,
                    hint: const Text('دیاری کردنی ماددەی  تازە...'),
                    isExpanded: true,
                    items:
                        rawMaterials.map((item) {
                          return DropdownMenuItem(value: item, child: Text(item.name));
                        }).toList(),
                    onChanged: (item) {
                      stfSetState(() {
                        _selectedRawMaterial = item;
                      });
                    },
                  ),
                  TextField(
                    controller: _materialQtyController,
                    decoration: const InputDecoration(labelText: 'بڕی پێویست'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('لابردن'),
                ),
                ElevatedButton(onPressed: _addMaterial, child: const Text('زیادکردن')),
              ],
            );
          },
        );
      },
    );
  }

  void _saveRecipe() {
    if (_recipeNameController.text.isEmpty) {
      _showError('Please enter a recipe name.');
      return;
    }
    if (_selectedFinishedGood == null) {
      _showError('Please select a finished good.');
      return;
    }
    if (_components.isEmpty) {
      _showError('Please add at least one raw material.');
      return;
    }

    context.read<ProductionCubit>().createRecipe(
      recipeName: _recipeNameController.text,
      finishedGood: _selectedFinishedGood!,
      components: _components,
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.orange));
  }

  @override
  Widget build(BuildContext context) {
    final itemsState = context.watch<ItemsCubit>().state;
    final productionState = context.watch<ProductionCubit>().state;
    final bool isLoading = productionState is ProductionRunLoading;

    return BlocListener<ProductionCubit, ProductionState>(
      listener: (context, state) {
        if (state is ProductionRunSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.green));
          context.pop(); // Go back to the previous page after success
        } else if (state is ProductionRunError) {
          _showError(state.error);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('دروستکردنی پێناسەی بەرهەمهێنان')),
        body:
            (itemsState is ItemsLoaded)
                ? _buildForm(itemsState.items, isLoading)
                : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildForm(List<Item> allItems, bool isLoading) {
    // Separate items into two lists for the dropdowns
    final finishedGoods = allItems.where((i) => i.isFinishedGood).toList();
    final rawMaterials = allItems.where((i) => !i.isFinishedGood).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('وردەکاری پێناسە', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _recipeNameController,
                    decoration: InputDecoration(
                      labelText: 'ناوی پێناسە',
                      prefixIcon: Icon(PhosphorIcons.listDashes()),
                    ),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Item>(
                    value: _selectedFinishedGood,
                    hint: const Text('مەوادێک دیاری بکە'),
                    isExpanded: true,
                    items:
                        finishedGoods.map((item) {
                          return DropdownMenuItem(value: item, child: Text(item.name));
                        }).toList(),
                    onChanged:
                        isLoading
                            ? null
                            : (item) {
                              setState(() {
                                _selectedFinishedGood = item;
                              });
                            },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  ListTile(
                    title: Text('مەوادەکەیەکان', style: Theme.of(context).textTheme.headlineSmall),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_circle),
                      color: Theme.of(context).primaryColor,
                      onPressed: () => _showAddMaterialDialog(rawMaterials),
                    ),
                  ),
                  const Divider(),
                  if (_components.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('هیچ ماددەیەک نەزیادکراوە.'),
                    ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _components.length,
                    itemBuilder: (context, index) {
                      final component = _components[index];
                      return ListTile(
                        leading: Icon(PhosphorIcons.package()),
                        title: Text(component.rawMaterial.name),
                        trailing: Text(
                          '${component.quantityRequired} ${component.rawMaterial.quantityType.abbreviation}',
                        ),
                        // Add long press to remove
                        onLongPress: () {
                          setState(() {
                            _components.removeAt(index);
                          });
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          CustomButton(text: 'تۆماری پێناس', onPressed: _saveRecipe, isLoading: isLoading),
        ],
      ),
    );
  }
}
