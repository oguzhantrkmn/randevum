import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/dashboard_stats.dart';
import '../models/upcoming_appointment.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.read(apiClientProvider));
});

class DashboardRepository {
  final ApiClient _apiClient;

  DashboardRepository(this._apiClient);

  Future<DashboardStats> getStats() async {
    final response = await _apiClient.get(ApiConstants.dashboardStats);
    final data = response.data;
    return DashboardStats.fromJson(
      data is Map<String, dynamic> && data.containsKey('data')
          ? data['data'] as Map<String, dynamic>
          : data as Map<String, dynamic>,
    );
  }

  Future<List<UpcomingAppointment>> getUpcomingAppointments() async {
    final response = await _apiClient.get(
      '${ApiConstants.appointments}/upcoming',
      queryParameters: {'limit': 10},
    );
    final data = response.data;
    final list = data is Map<String, dynamic> && data.containsKey('data')
        ? data['data'] as List
        : data as List;
    return list.map((e) => UpcomingAppointment.fromJson(e as Map<String, dynamic>)).toList();
  }
}
