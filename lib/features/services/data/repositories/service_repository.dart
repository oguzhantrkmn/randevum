import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/service_model.dart';

final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  return ServiceRepository(ref.read(apiClientProvider));
});

class ServiceRepository {
  final ApiClient _apiClient;
  ServiceRepository(this._apiClient);

  Future<List<ServiceModel>> getServices({int page = 1, int limit = 50}) async {
    final response = await _apiClient.get(
      ApiConstants.services,
      queryParameters: {'page': page, 'limit': limit},
    );
    final list = response.data['data'] as List;
    return list.map((e) => ServiceModel.fromJson(e)).toList();
  }

  Future<ServiceModel> createService(Map<String, dynamic> data) async {
    final response = await _apiClient.post(ApiConstants.services, data: data);
    return ServiceModel.fromJson(response.data['data']);
  }

  Future<ServiceModel> updateService(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('${ApiConstants.services}/$id', data: data);
    return ServiceModel.fromJson(response.data['data']);
  }

  Future<void> deleteService(String id) async {
    await _apiClient.delete('${ApiConstants.services}/$id');
  }
}
