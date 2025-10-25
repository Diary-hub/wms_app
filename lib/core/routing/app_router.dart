import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wms_app/core/widgets/app_shell.dart';
import 'package:wms_app/features/auth/view/login_page.dart';
import 'package:wms_app/features/dashboard/view/dashboard_page.dart';
import 'package:wms_app/features/items/view/items_page.dart';
import 'package:wms_app/features/production/view/create_recipe_page.dart';
import 'package:wms_app/features/production/view/production_page.dart';
import 'package:wms_app/features/settings/view/settings_page.dart';
import 'package:wms_app/features/summary/view/summary_page.dart';
import 'package:wms_app/features/transactions/view/transactions_page.dart';
import 'package:wms_app/features/transactions/view/item_history_page.dart';
import 'package:wms_app/features/items/view/add_item_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/login', // Start at the login page
    routes: [
      // 1. The Login Route (no shell)
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),

      // 2. The Main App Routes (all use the AppShell)
      ShellRoute(
        // The "shell" is our AppShell widget
        builder: (context, state, child) {
          return AppShell(child: child);
        },
        // These are the pages that will be displayed *inside* the shell
        routes: [
          GoRoute(path: '/dashboard', builder: (context, state) => const DashboardPage()),
          GoRoute(
            path: '/items',
            builder: (context, state) => const ItemsPage(),
            // --- ADD THIS NESTED ROUTE ---
            routes: [
              GoRoute(
                path: ':id/history', // This captures the ID
                builder: (context, state) {
                  final itemId = state.pathParameters['id']!;
                  return ItemHistoryPage(itemId: itemId);
                },
              ),
              GoRoute(
                // <-- ADD THIS NEW ROUTE
                path: 'add-new',
                builder: (context, state) => const AddItemPage(),
              ),
            ],
            // -----------------------------
          ),
          GoRoute(path: '/transactions', builder: (context, state) => const TransactionsPage()),
          GoRoute(
            path: '/production',
            builder: (context, state) => const ProductionPage(),
            routes: [
              // <-- ADD THIS NESTED ROUTE
              GoRoute(path: 'create-recipe', builder: (context, state) => const CreateRecipePage()),
            ],
          ),
          GoRoute(path: '/summary', builder: (context, state) => const SummaryPage()),
          GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
        ],
      ),
    ],
  );
}
