import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:wms_app/core/theme/app_theme.dart';
import 'package:wms_app/core/widgets/stat_card.dart';
import 'package:wms_app/features/dashboard/cubit/dashboard_cubit.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardCubit>().fetchDashboardStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('داشبۆرد')),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading || state is DashboardInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is DashboardError) {
            return Center(child: Text(state.error));
          }
          if (state is DashboardLoaded) {
            return _buildDashboard(context, state.stats);
          }
          return Container();
        },
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, Map<String, dynamic> stats) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // --- 1. Stat Cards ---
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              StatCard(
                title: 'کاڵای هاتووی ئەمڕۆ',
                value: stats['importsToday'].toString(),
                icon: PhosphorIcons.arrowCircleUp(),
                iconColor: AppTheme.importColor,
              ),
              StatCard(
                title: 'کاڵای دەرچووی ئەمڕۆ',
                value: stats['exportsToday'].toString(),
                icon: PhosphorIcons.arrowCircleDown(),
                iconColor: AppTheme.exportColor,
              ),
              StatCard(
                title: 'ئاگاداری کەمی',
                value: stats['lowStockItems'].toString(),
                icon: PhosphorIcons.warning(),
                iconColor: AppTheme.alertColor,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // --- 2. Chart ---
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'زۆرترین کاڵای دەرچوو (ئەمڕۆ)',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 300,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        barGroups: stats['topItemsChartData'],
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final labels = stats['topItemLabels'] as Map<int, String>;
                                return SideTitleWidget(
                                  axisSide: meta.axisSide,
                                  child: Text(labels[value.toInt()] ?? ''),
                                );
                              },
                              reservedSize: 38,
                            ),
                          ),
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
