import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:wms_app/core/widgets/custom_button.dart';
import 'package:wms_app/data/models/production_recipe.dart';
import 'package:wms_app/features/production/cubit/production_cubit.dart';

class ProductionPage extends StatefulWidget {
  const ProductionPage({super.key});

  @override
  State<ProductionPage> createState() => _ProductionPageState();
}

class _ProductionPageState extends State<ProductionPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // --- ADD THIS LISTENER ---
    // This rebuilds the widget on tab change so we can show/hide the button
    _tabController.addListener(() {
      setState(() {});
    });
    // -------------------------
    context.read<ProductionCubit>().fetchRecipes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- ADD THIS FLOATING ACTION BUTTON ---
      floatingActionButton:
          _tabController.index ==
                  1 // Only show on Tab 2
              ? FloatingActionButton(
                onPressed: () {
                  // Navigate to the new page
                  context.go('/production/create-recipe');
                },
                child: Icon(PhosphorIcons.plus()),
              )
              : null,
      // -------------------------------------
      appBar: AppBar(
        title: const Text('Production'),
        bottom: TabBar(
          labelColor: Colors.yellow,
          unselectedLabelColor: Colors.white,
          indicatorColor: Colors.orange,
          controller: _tabController,
          tabs: [
            Tab(text: 'بەرهەمهێنان', icon: Icon(PhosphorIcons.play())),
            Tab(text: 'پێناسی بەرهەم', icon: Icon(PhosphorIcons.listDashes())),
          ],
        ),
      ),
      body: BlocListener<ProductionCubit, ProductionState>(
        listener: (context, state) {
          if (state is ProductionRunSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.green));
          } else if (state is ProductionRunError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error), backgroundColor: Colors.red));
          }
        },
        child: TabBarView(
          controller: _tabController,
          children: const [_ProductionRunForm(), _RecipeList()],
        ),
      ),
    );
  }
}

// --- TAB 1: PRODUCTION RUN FORM ---
class _ProductionRunForm extends StatefulWidget {
  const _ProductionRunForm();

  @override
  State<_ProductionRunForm> createState() => _ProductionRunFormState();
}

class _ProductionRunFormState extends State<_ProductionRunForm> {
  final _quantityController = TextEditingController();
  final _personController = TextEditingController(); // <-- NEW
  final _dateController = TextEditingController(); // <-- NEW
  ProductionRecipe? _selectedRecipe;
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

  void _submitProductionRun() {
    final quantity = double.tryParse(_quantityController.text);
    final personName = _personController.text; // <-- NEW

    if (_selectedRecipe == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a recipe'), backgroundColor: Colors.orange),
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
          content: Text('Please enter the operator\'s name'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    // --- END NEW VALIDATION ---

    context.read<ProductionCubit>().executeProductionRun(
      recipe: _selectedRecipe!,
      quantity: quantity,
      personName: personName, // <-- NEW
      date: _selectedDate, // <-- NEW
    );

    // Clear fields
    _quantityController.clear();
    _personController.clear(); // <-- NEW
    setState(() {
      _selectedDate = DateTime.now();
      _dateController.text = DateFormat.yMd().format(_selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Watch for loading states
    final state = context.watch<ProductionCubit>().state;
    final bool isLoading = state is ProductionRunLoading;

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
                // --- RECIPE DROPDOWN ---
                BlocBuilder<ProductionCubit, ProductionState>(
                  builder: (context, state) {
                    if (state is ProductionLoaded) {
                      return DropdownButtonFormField<ProductionRecipe>(
                        value: _selectedRecipe,
                        hint: const Text('پێناسێک دیاری بکە'),
                        isExpanded: true,
                        items:
                            state.recipes.map((recipe) {
                              return DropdownMenuItem(value: recipe, child: Text(recipe.name));
                            }).toList(),
                        onChanged:
                            isLoading
                                ? null
                                : (recipe) {
                                  setState(() {
                                    _selectedRecipe = recipe;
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
                  controller: _quantityController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'بڕی بەرهەم',
                    prefixIcon: Icon(PhosphorIcons.package()),
                  ),
                  enabled: !isLoading,
                ),

                const SizedBox(height: 16),

                // --- NEW PERSON FIELD ---
                TextField(
                  controller: _personController,
                  decoration: InputDecoration(
                    labelText: 'ناوی کارمەند',
                    prefixIcon: Icon(PhosphorIcons.user()),
                  ),
                  enabled: !isLoading,
                ),
                const SizedBox(height: 16),

                // --- NEW DATE FIELD ---
                TextField(
                  controller: _dateController,
                  decoration: InputDecoration(
                    labelText: 'بەرواری بەرهەمهێنان',
                    prefixIcon: Icon(PhosphorIcons.calendar()),
                  ),
                  readOnly: true, // Makes it uneditable
                  onTap: () => _selectDate(context), // Shows picker on tap
                  enabled: !isLoading,
                ),
                const SizedBox(height: 24),

                // --- SUBMIT BUTTON ---
                CustomButton(
                  text: 'دەستپێکردنی بەرهەمهێنان',
                  onPressed: _submitProductionRun,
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

// --- TAB 2: RECIPE LIST ---
class _RecipeList extends StatelessWidget {
  const _RecipeList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductionCubit, ProductionState>(
      builder: (context, state) {
        if (state is ProductionLoading || state is ProductionInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ProductionLoaded || state is ProductionRunLoading) {
          List<ProductionRecipe> recipes = [];
          if (state is ProductionLoaded) recipes = state.recipes;
          if (state is ProductionRunLoading &&
              context.read<ProductionCubit>().state is ProductionLoaded) {
            // A bit of logic to keep showing the list while running
            recipes = (context.read<ProductionCubit>().state as ProductionLoaded).recipes;
          }

          if (recipes.isEmpty) {
            return const Center(child: Text('No recipes found.'));
          }

          return ListView.builder(
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              // Use an ExpansionTile to show components
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ExpansionTile(
                  leading: Icon(PhosphorIcons.factory()),
                  title: Text(recipe.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Creates: ${recipe.finishedGood.name}'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Bill of Materials:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          ...recipe.components.map((component) {
                            return ListTile(
                              dense: true,
                              leading: Icon(PhosphorIcons.package(), size: 18),
                              title: Text(component.rawMaterial.name),
                              trailing: Text(
                                '${component.quantityRequired} ${component.rawMaterial.quantityType.abbreviation}',
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }

        if (state is ProductionError) {
          return Center(child: Text(state.error));
        }

        return Container();
      },
    );
  }
}
