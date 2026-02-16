import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/service_model.dart';
import '../../data/repositories/service_repository.dart';

final serviceListProvider = FutureProvider.autoDispose<List<ServiceModel>>((ref) async {
  final repo = ref.read(serviceRepositoryProvider);
  return repo.getServices();
});
