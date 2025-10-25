part of 'dashboard_cubit.dart';

@immutable
abstract class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardError extends DashboardState {
  final String error;
  DashboardError(this.error);
}

class DashboardLoaded extends DashboardState {
  // We'll just use a Map for simple mock stats
  final Map<String, dynamic> stats;
  DashboardLoaded(this.stats);
}
