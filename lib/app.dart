import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wms_app/core/routing/app_router.dart';
import 'package:wms_app/core/theme/app_theme.dart';
import 'package:wms_app/features/auth/cubit/auth_cubit.dart';
import 'package:wms_app/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:wms_app/features/items/cubit/items_cubit.dart';
import 'package:wms_app/features/production/cubit/production_cubit.dart';
// Import the new cubit
import 'package:wms_app/features/settings/cubit/settings_cubit.dart';
import 'package:wms_app/features/transactions/cubit/transaction_cubit.dart';
import 'package:wms_app/features/transactions/cubit_history/item_history_cubit.dart';

class WmsApp extends StatelessWidget {
  const WmsApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Use MultiBlocProvider to provide multiple cubits
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => SettingsCubit()),
        BlocProvider(create: (context) => ItemsCubit()),
        BlocProvider(create: (context) => ItemHistoryCubit()),
        BlocProvider(create: (context) => DashboardCubit()), // <-- ADD THIS
        BlocProvider(create: (context) => TransactionCubit(context.read<ItemsCubit>())),
        BlocProvider(create: (context) => ProductionCubit(context.read<ItemsCubit>())),
      ],
      child: MaterialApp.router(
        routerConfig: AppRouter.router,
        title: 'WMS - Warehouse Management',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
      ),
    );
  }
}
