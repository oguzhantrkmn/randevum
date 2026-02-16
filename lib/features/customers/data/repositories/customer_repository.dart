import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/customer_model.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(ref.read(apiClientProvider));
});

class CustomerRepository {
  final ApiClient _apiClient;
  CustomerRepository(this._apiClient);

  Future<List<CustomerModel>> getCustomers({int page = 1, int limit = 20, String? search}) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (search != null && search.isNotEmpty) params['search'] = search;
    final response = await _apiClient.get(ApiConstants.customers, queryParameters: params);
    final list = response.data['data'] as List;
    return list.map((e) => CustomerModel.fromJson(e)).toList();
  }

  Future<CustomerModel> getCustomer(String id) async {
    final response = await _apiClient.get('${ApiConstants.customers}/$id');
    return CustomerModel.fromJson(response.data['data']);
  }

  Future<CustomerModel> createCustomer(Map<String, dynamic> data) async {
    final response = await _apiClient.post(ApiConstants.customers, data: data);
    return CustomerModel.fromJson(response.data['data']);
  }

  Future<CustomerModel> updateCustomer(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('${ApiConstants.customers}/$id', data: data);
    return CustomerModel.fromJson(response.data['data']);
  }

  Future<void> deleteCustomer(String id) async {
    await _apiClient.delete('${ApiConstants.customers}/$id');
  }
}
