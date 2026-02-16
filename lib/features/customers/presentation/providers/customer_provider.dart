import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/customer_model.dart';
import '../../data/repositories/customer_repository.dart';

final customerListProvider = FutureProvider.autoDispose<List<CustomerModel>>((ref) async {
  final repo = ref.read(customerRepositoryProvider);
  return repo.getCustomers();
});

final customerDetailProvider = FutureProvider.autoDispose.family<CustomerModel, String>((ref, id) async {
  final repo = ref.read(customerRepositoryProvider);
  return repo.getCustomer(id);
});

final customerSearchProvider = StateProvider<String>((ref) => '');
