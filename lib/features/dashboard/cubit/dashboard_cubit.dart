import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:fl_chart/fl_chart.dart'; // Import fl_chart

part 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit() : super(DashboardInitial());

  Future<void> fetchDashboardStats() async {
    emit(DashboardLoading());
    try {
      // --- MOCK API CALL ---
      await Future.delayed(const Duration(milliseconds: 600));

      final mockStats = {
        'importsToday': 1204,
        'exportsToday': 890,
        'lowStockItems': 8,
        'topItemsChartData': [
          BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 150, width: 20)]),
          BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 120, width: 20)]),
          BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 90, width: 20)]),
          BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 75, width: 20)]),
          BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 40, width: 20)]),
        ],
        'topItemLabels': {
          0: 'M6 Bolt',
          1: 'Sheet Metal',
          2: 'Product A-12',
          3: 'M8 Nut',
          4: 'Red Paint',
        },
      };

      emit(DashboardLoaded(mockStats));
    } catch (e) {
      emit(DashboardError('Failed to load dashboard data'));
    }
  }
}
