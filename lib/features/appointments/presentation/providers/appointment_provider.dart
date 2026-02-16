import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/appointment_model.dart';
import '../../data/repositories/appointment_repository.dart';

final appointmentListProvider = FutureProvider.autoDispose.family<List<AppointmentModel>, String?>((ref, status) async {
  final repo = ref.read(appointmentRepositoryProvider);
  return repo.getAppointments(status: status);
});

final appointmentDetailProvider = FutureProvider.autoDispose.family<AppointmentModel, String>((ref, id) async {
  final repo = ref.read(appointmentRepositoryProvider);
  return repo.getAppointment(id);
});

final calendarAppointmentsProvider = FutureProvider.autoDispose.family<List<AppointmentModel>, String>((ref, date) async {
  final repo = ref.read(appointmentRepositoryProvider);
  return repo.getCalendarAppointments(date);
});

final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());
