import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/dashboard_stats.dart';
import '../../data/models/upcoming_appointment.dart';
import '../../data/repositories/dashboard_repository.dart';

final dashboardStatsProvider = FutureProvider.autoDispose<DashboardStats>((ref) async {
  final repo = ref.read(dashboardRepositoryProvider);
  return repo.getStats();
});

final upcomingAppointmentsProvider =
    FutureProvider.autoDispose<List<UpcomingAppointment>>((ref) async {
  final repo = ref.read(dashboardRepositoryProvider);
  return repo.getUpcomingAppointments();
});
