import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/city_model.dart';
import '../../data/models/district_model.dart';
import '../../data/repositories/location_repository.dart';

final citiesProvider = FutureProvider<List<CityModel>>((ref) async {
  return ref.read(locationRepositoryProvider).getCities();
});

final districtsProvider = FutureProvider.family<List<DistrictModel>, int>((ref, cityId) async {
  return ref.read(locationRepositoryProvider).getDistricts(cityId);
});
