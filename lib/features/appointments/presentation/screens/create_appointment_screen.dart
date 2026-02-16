import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../customers/data/models/customer_model.dart';
import '../../../customers/data/repositories/customer_repository.dart';
import '../../../services/data/models/service_model.dart';
import '../../../services/data/repositories/service_repository.dart';
import '../../../staff/data/models/staff_model.dart';
import '../../../staff/data/repositories/staff_repository.dart';
import '../../data/repositories/appointment_repository.dart';

final _customersForPickerProvider = FutureProvider.autoDispose<List<CustomerModel>>((ref) async {
  final repo = ref.read(customerRepositoryProvider);
  return repo.getCustomers();
});

final _servicesForPickerProvider = FutureProvider.autoDispose<List<ServiceModel>>((ref) async {
  final repo = ref.read(serviceRepositoryProvider);
  return repo.getServices();
});

final _staffForPickerProvider = FutureProvider.autoDispose<List<StaffModel>>((ref) async {
  final repo = ref.read(staffRepositoryProvider);
  return repo.getStaff();
});

class CreateAppointmentScreen extends ConsumerStatefulWidget {
  const CreateAppointmentScreen({super.key});

  @override
  ConsumerState<CreateAppointmentScreen> createState() => _CreateAppointmentScreenState();
}

class _CreateAppointmentScreenState extends ConsumerState<CreateAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  String? _selectedCustomerId;
  String? _selectedServiceId;
  String? _selectedStaffId;
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  bool _isLoading = false;

  final List<String> _timeSlots = [];

  @override
  void initState() {
    super.initState();
    _generateTimeSlots();
  }

  void _generateTimeSlots() {
    for (int hour = 9; hour < 20; hour++) {
      _timeSlots.add('${hour.toString().padLeft(2, '0')}:00');
      _timeSlots.add('${hour.toString().padLeft(2, '0')}:30');
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _createAppointment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomerId == null || _selectedServiceId == null || _selectedTime == null) {
      context.showSnackBar('Lütfen tüm alanları doldurun', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final data = <String, dynamic>{
        'customer_id': _selectedCustomerId,
        'service_id': _selectedServiceId,
        'appointment_date': _selectedDate.toIso8601String().split('T')[0],
        'start_time': _selectedTime,
        'notes': _notesController.text.isEmpty ? null : _notesController.text,
      };
      if (_selectedStaffId != null) {
        data['staff_id'] = _selectedStaffId;
      }
      await ref.read(appointmentRepositoryProvider).createAppointment(data);
      if (mounted) {
        context.showSuccessSnackBar('Randevu oluşturuldu');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar('Randevu oluşturulamadı', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(_customersForPickerProvider);
    final servicesAsync = ref.watch(_servicesForPickerProvider);
    final staffAsync = ref.watch(_staffForPickerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.newAppointment),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.lg),
          children: [
            // Customer picker
            Text(AppStrings.selectCustomer, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSizes.sm),
            customersAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('Müşteriler yüklenemedi'),
              data: (customers) {
                if (customers.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(AppSizes.md),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 18, color: AppColors.warning),
                        const SizedBox(width: AppSizes.sm),
                        Expanded(
                          child: Text(
                            'Henüz müşteri eklenmemiş. Önce müşteri ekleyin.',
                            style: context.textTheme.bodySmall?.copyWith(color: AppColors.warning),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/customers/create'),
                          child: const Text('Ekle'),
                        ),
                      ],
                    ),
                  );
                }
                return DropdownButtonFormField<String>(
                  value: _selectedCustomerId,
                  decoration: const InputDecoration(
                    hintText: 'Müşteri seçin',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  items: customers
                      .map((c) => DropdownMenuItem(value: c.id, child: Text(c.fullName)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCustomerId = v),
                  validator: (v) => v == null ? 'Müşteri seçin' : null,
                );
              },
            ),
            const SizedBox(height: AppSizes.lg),

            // Service picker
            Text(AppStrings.selectService, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSizes.sm),
            servicesAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('Hizmetler yüklenemedi'),
              data: (services) {
                if (services.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(AppSizes.md),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 18, color: AppColors.warning),
                        const SizedBox(width: AppSizes.sm),
                        Expanded(
                          child: Text(
                            'Henüz hizmet eklenmemiş. Önce hizmet ekleyin.',
                            style: context.textTheme.bodySmall?.copyWith(color: AppColors.warning),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/services/create'),
                          child: const Text('Ekle'),
                        ),
                      ],
                    ),
                  );
                }
                return DropdownButtonFormField<String>(
                  value: _selectedServiceId,
                  decoration: const InputDecoration(
                    hintText: 'Hizmet seçin',
                    prefixIcon: Icon(Icons.design_services_outlined),
                  ),
                  items: services
                      .map((s) => DropdownMenuItem(
                            value: s.id,
                            child: Text('${s.name} - ${s.price.toCurrency} (${s.duration} dk)'),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedServiceId = v),
                  validator: (v) => v == null ? 'Hizmet seçin' : null,
                );
              },
            ),
            const SizedBox(height: AppSizes.lg),

            // Staff picker
            Text(AppStrings.selectStaff, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSizes.sm),
            staffAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('Personel yüklenemedi'),
              data: (staff) {
                if (staff.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(AppSizes.md),
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                    ),
                    child: Text(
                      'Henüz personel eklenmemiş (opsiyonel)',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  );
                }
                return DropdownButtonFormField<String?>(
                  value: _selectedStaffId,
                  decoration: const InputDecoration(
                    hintText: 'Personel seçin (opsiyonel)',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('Seçilmedi')),
                    ...staff.map((s) => DropdownMenuItem<String?>(value: s.id, child: Text(s.name))),
                  ],
                  onChanged: (v) => setState(() => _selectedStaffId = v),
                );
              },
            ),
            const SizedBox(height: AppSizes.lg),

            // Date picker
            Text(AppStrings.selectDate, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSizes.sm),
            InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(AppSizes.radiusMD),
              child: InputDecorator(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  DateFormat('d MMMM yyyy, EEEE', 'tr_TR').format(_selectedDate),
                  style: context.textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.lg),

            // Time slot picker
            Text(AppStrings.selectTime, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSizes.sm),
            Wrap(
              spacing: AppSizes.sm,
              runSpacing: AppSizes.sm,
              children: _timeSlots.map((time) {
                final isSelected = _selectedTime == time;
                return ChoiceChip(
                  label: Text(time),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() => _selectedTime = selected ? time : null);
                  },
                  selectedColor: AppColors.primaryContainer,
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.primary : null,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                );
              }).toList(),
            ),
            if (_selectedTime == null) ...[
              const SizedBox(height: AppSizes.xs),
              Text(
                'Bir saat seçin',
                style: context.textTheme.bodySmall?.copyWith(color: AppColors.warning),
              ),
            ],
            const SizedBox(height: AppSizes.lg),

            // Notes
            AppTextField(
              controller: _notesController,
              label: 'Notlar (opsiyonel)',
              hint: 'Randevuyla ilgili notlar...',
              maxLines: 3,
              prefixIcon: Icons.notes,
            ),
            const SizedBox(height: AppSizes.xl),

            // Submit button
            AppButton(
              text: AppStrings.confirmAppointment,
              onPressed: _createAppointment,
              isLoading: _isLoading,
              icon: Icons.check,
            ),
            const SizedBox(height: AppSizes.lg),
          ],
        ),
      ),
    );
  }
}
