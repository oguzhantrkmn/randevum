import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/staff_model.dart';

final staffRepositoryProvider = Provider<StaffRepository>((ref) {
  return StaffRepository(ref.read(apiClientProvider));
});

class StaffRepository {
  final ApiClient _apiClient;
  StaffRepository(this._apiClient);

  Future<List<StaffModel>> getStaff({
    int page = 1,
    int limit = 100,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    final response = await _apiClient.get(ApiConstants.staff, queryParameters: params);
    final list = response.data['data'] is List ? response.data['data'] as List : [];
    return list.map((e) => StaffModel.fromJson(e)).toList();
  }
}
