import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/city_model.dart';
import '../models/district_model.dart';

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepository(ref.read(apiClientProvider));
});

class LocationRepository {
  final ApiClient _apiClient;

  LocationRepository(this._apiClient);

  Future<List<CityModel>> getCities() async {
    final response = await _apiClient.get(ApiConstants.cities);
    final data = response.data['data'] as List;
    return data.map((e) => CityModel.fromJson(e)).toList();
  }

  Future<List<DistrictModel>> getDistricts(int cityId) async {
    final response = await _apiClient.get(ApiConstants.districts(cityId));
    final data = response.data['data'] as List;
    return data.map((e) => DistrictModel.fromJson(e)).toList();
  }
}
