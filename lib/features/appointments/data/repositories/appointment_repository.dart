import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/appointment_model.dart';

final appointmentRepositoryProvider = Provider<AppointmentRepository>((ref) {
  return AppointmentRepository(ref.read(apiClientProvider));
});

class AppointmentRepository {
  final ApiClient _apiClient;
  AppointmentRepository(this._apiClient);

  Future<List<AppointmentModel>> getAppointments({
    int page = 1,
    int limit = 20,
    String? status,
    String? date,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (status != null) params['status'] = status;
    if (date != null) params['date'] = date;
    final response = await _apiClient.get(ApiConstants.appointments, queryParameters: params);
    final list = response.data['data'] as List;
    return list.map((e) => AppointmentModel.fromJson(e)).toList();
  }

  Future<AppointmentModel> getAppointment(String id) async {
    final response = await _apiClient.get('${ApiConstants.appointments}/$id');
    return AppointmentModel.fromJson(response.data['data']);
  }

  Future<List<AppointmentModel>> getCalendarAppointments(String date) async {
    final response = await _apiClient.get(
      ApiConstants.appointmentCalendar,
      queryParameters: {'date': date},
    );
    final list = response.data['data'] as List;
    return list.map((e) => AppointmentModel.fromJson(e)).toList();
  }

  Future<AppointmentModel> createAppointment(Map<String, dynamic> data) async {
    final response = await _apiClient.post(ApiConstants.appointments, data: data);
    return AppointmentModel.fromJson(response.data['data']);
  }

  Future<AppointmentModel> updateAppointmentStatus(String id, String status) async {
    final response = await _apiClient.patch(
      '${ApiConstants.appointments}/$id/status',
      data: {'status': status},
    );
    return AppointmentModel.fromJson(response.data['data']);
  }

  Future<void> cancelAppointment(String id) async {
    await _apiClient.patch(
      '${ApiConstants.appointments}/$id/status',
      data: {'status': 'cancelled'},
    );
  }
}
