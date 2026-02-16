import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/business_model.dart';

final businessRepositoryProvider = Provider<BusinessRepository>((ref) {
  return BusinessRepository(ref.read(apiClientProvider));
});

class BusinessRepository {
  final ApiClient _apiClient;

  BusinessRepository(this._apiClient);

  Future<List<BusinessModel>> getBusinesses({
    int? categoryId,
    int? cityId,
    int? districtId,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (categoryId != null) queryParams['category_id'] = categoryId;
    if (cityId != null) queryParams['city_id'] = cityId;
    if (districtId != null) queryParams['district_id'] = districtId;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    final response = await _apiClient.get(
      ApiConstants.businesses,
      queryParameters: queryParams,
    );
    final data = response.data['data'] as List;
    return data.map((e) => BusinessModel.fromJson(e)).toList();
  }

  Future<BusinessDetailModel> getBusinessDetail(String id) async {
    final response = await _apiClient.get(ApiConstants.businessDetail(id));
    return BusinessDetailModel.fromJson(response.data['data']);
  }
}
