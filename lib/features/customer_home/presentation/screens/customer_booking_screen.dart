import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../common/data/models/business_model.dart';
import '../../../common/data/repositories/business_repository.dart';

final _bookingBusinessProvider = FutureProvider.family<BusinessDetailModel, String>((ref, id) {
  return ref.read(businessRepositoryProvider).getBusinessDetail(id);
});

class CustomerBookingScreen extends ConsumerStatefulWidget {
  final String businessId;
  const CustomerBookingScreen({super.key, required this.businessId});

  @override
  ConsumerState<CustomerBookingScreen> createState() => _CustomerBookingScreenState();
}

class _CustomerBookingScreenState extends ConsumerState<CustomerBookingScreen> {
  int _step = 0;
  String? _selectedServiceId;
  String? _selectedStaffId;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedTime;
  List<Map<String, dynamic>> _availableSlots = [];
  bool _loadingSlots = false;
  bool _booking = false;

  Future<void> _loadSlots() async {
    if (_selectedServiceId == null) return;
    setState(() {
      _loadingSlots = true;
      _availableSlots = [];
      _selectedTime = null;
    });
    try {
      final apiClient = ref.read(apiClientProvider);
      final response = await apiClient.get(
        ApiConstants.availableSlots,
        queryParameters: {
          'tenant_id': widget.businessId,
          'service_id': _selectedServiceId,
          'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
          if (_selectedStaffId != null) 'staff_id': _selectedStaffId,
        },
      );
      final data = response.data['data'] as List;
      setState(() {
        _availableSlots = data.map((e) => Map<String, dynamic>.from(e)).toList();
        _loadingSlots = false;
      });
    } catch (e) {
      setState(() => _loadingSlots = false);
      if (mounted) {
        context.showSnackBar('Müsait saatler yüklenemedi', isError: true);
      }
    }
  }

  Future<void> _bookAppointment() async {
    if (_selectedServiceId == null || _selectedTime == null) return;
    setState(() => _booking = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.post(
        ApiConstants.bookAppointment,
        data: {
          'tenant_id': widget.businessId,
          'service_id': _selectedServiceId,
          'staff_id': _selectedStaffId,
          'appointment_date': DateFormat('yyyy-MM-dd').format(_selectedDate),
          'start_time': _selectedTime,
        },
      );
      if (mounted) {
        context.showSnackBar('Randevu oluşturuldu!');
        context.go('/my-appointments');
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar('Randevu oluşturulamadı', isError: true);
      }
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final businessAsync = ref.watch(_bookingBusinessProvider(widget.businessId));

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.bookAppointment)),
      body: businessAsync.when(
        data: (detail) => _buildSteps(context, detail),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                const SizedBox(height: AppSizes.md),
                Text('İşletme bilgileri yüklenemedi', style: context.textTheme.bodyLarge),
                const SizedBox(height: AppSizes.md),
                AppButton(
                  text: AppStrings.retry,
                  onPressed: () => ref.invalidate(_bookingBusinessProvider(widget.businessId)),
                  isFullWidth: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSteps(BuildContext context, BusinessDetailModel detail) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSizes.md),
          child: Row(
            children: [
              _StepDot(index: 0, current: _step, label: 'Hizmet'),
              Expanded(child: Container(height: 2, color: _step > 0 ? AppColors.primary : AppColors.neutral300)),
              _StepDot(index: 1, current: _step, label: 'Tarih'),
              Expanded(child: Container(height: 2, color: _step > 1 ? AppColors.primary : AppColors.neutral300)),
              _StepDot(index: 2, current: _step, label: 'Saat'),
              Expanded(child: Container(height: 2, color: _step > 2 ? AppColors.primary : AppColors.neutral300)),
              _StepDot(index: 3, current: _step, label: 'Onayla'),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _buildCurrentStep(context, detail),
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentStep(BuildContext context, BusinessDetailModel detail) {
    switch (_step) {
      case 0:
        return _buildServiceStep(context, detail);
      case 1:
        return _buildDateStep(context);
      case 2:
        return _buildTimeStep(context);
      case 3:
        return _buildConfirmStep(context, detail);
      default:
        return const SizedBox();
    }
  }

  Widget _buildServiceStep(BuildContext context, BusinessDetailModel detail) {
    return ListView(
      key: const ValueKey('step0'),
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        Text('Hizmet Seçin', style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSizes.md),

        // Empty state for services
        if (detail.services.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.xl, horizontal: AppSizes.lg),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppSizes.radiusMD),
              border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                const Icon(Icons.info_outline_rounded, size: 40, color: AppColors.warning),
                const SizedBox(height: AppSizes.sm),
                Text(
                  'Bu işletmenin henüz hizmeti bulunmuyor',
                  style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  'İşletme hizmet eklediğinde randevu alabilirsiniz',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

        // Service list
        ...detail.services.map((service) {
          final isSelected = _selectedServiceId == service.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.sm),
            child: Material(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.08)
                  : Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(AppSizes.radiusMD),
              child: InkWell(
                onTap: () => setState(() => _selectedServiceId = service.id),
                borderRadius: BorderRadius.circular(AppSizes.radiusMD),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.sm),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMD),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        color: isSelected ? AppColors.primary : AppColors.neutral300,
                        size: 24,
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service.name,
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${service.duration} dk',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${service.price.toStringAsFixed(0)} ${AppStrings.currency}',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),

        if (detail.staff.isNotEmpty) ...[
          const SizedBox(height: AppSizes.lg),
          Text('Personel Seçin (İsteğe bağlı)', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSizes.sm),
          Wrap(
            spacing: AppSizes.sm,
            runSpacing: AppSizes.sm,
            children: [
              FilterChip(
                label: const Text('Fark Etmez'),
                selected: _selectedStaffId == null,
                onSelected: (_) => setState(() => _selectedStaffId = null),
                selectedColor: AppColors.primary.withValues(alpha: 0.15),
                checkmarkColor: AppColors.primary,
              ),
              ...detail.staff.map((s) => FilterChip(
                    label: Text(s.fullName),
                    selected: _selectedStaffId == s.id,
                    onSelected: (_) => setState(() => _selectedStaffId = s.id),
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    checkmarkColor: AppColors.primary,
                  )),
            ],
          ),
        ],
        const SizedBox(height: AppSizes.xl),

        if (detail.services.isNotEmpty)
          AppButton(
            text: 'Devam',
            onPressed: _selectedServiceId != null ? () => setState(() => _step = 1) : null,
          )
        else
          AppButton(
            text: 'Geri Dön',
            onPressed: () => context.pop(),
            variant: AppButtonVariant.outlined,
          ),

        if (_selectedServiceId == null && detail.services.isNotEmpty) ...[
          const SizedBox(height: AppSizes.sm),
          Text(
            'Devam etmek için bir hizmet seçin',
            style: context.textTheme.bodySmall?.copyWith(
              color: AppColors.warning,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildDateStep(BuildContext context) {
    return ListView(
      key: const ValueKey('step1'),
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        Text('Tarih Seçin', style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSizes.md),
        AppCard(
          padding: const EdgeInsets.all(AppSizes.sm),
          child: CalendarDatePicker(
            initialDate: _selectedDate,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 60)),
            onDateChanged: (date) => setState(() => _selectedDate = date),
          ),
        ),
        const SizedBox(height: AppSizes.md),
        Container(
          padding: const EdgeInsets.all(AppSizes.md),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppSizes.radiusSM),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_rounded, size: 20, color: AppColors.primary),
              const SizedBox(width: AppSizes.sm),
              Text(
                DateFormat('d MMMM yyyy, EEEE', 'tr_TR').format(_selectedDate),
                style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: AppColors.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.xl),
        Row(
          children: [
            Expanded(
              child: AppButton(
                text: 'Geri',
                onPressed: () => setState(() => _step = 0),
                variant: AppButtonVariant.outlined,
              ),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: AppButton(
                text: 'Devam',
                onPressed: () {
                  setState(() => _step = 2);
                  _loadSlots();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeStep(BuildContext context) {
    final availableCount = _availableSlots.where((s) => s['available'] == true).length;

    return ListView(
      key: const ValueKey('step2'),
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        Text('Saat Seçin', style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSizes.xs),
        Row(
          children: [
            const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.neutral500),
            const SizedBox(width: 6),
            Text(
              DateFormat('d MMMM yyyy, EEEE', 'tr_TR').format(_selectedDate),
              style: context.textTheme.bodyMedium?.copyWith(color: AppColors.neutral500),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.md),
        if (_loadingSlots)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSizes.xxl),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_availableSlots.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.xl, horizontal: AppSizes.lg),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppSizes.radiusMD),
            ),
            child: Column(
              children: [
                const Icon(Icons.schedule_outlined, size: 40, color: AppColors.warning),
                const SizedBox(height: AppSizes.sm),
                Text(
                  'Bu tarihte müsait saat bulunamadı',
                  style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  'Farklı bir tarih seçmeyi deneyin',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          )
        else ...[
          Text(
            '$availableCount müsait saat',
            style: context.textTheme.bodySmall?.copyWith(color: AppColors.success, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSizes.sm),
          Wrap(
            spacing: AppSizes.sm,
            runSpacing: AppSizes.sm,
            children: _availableSlots.map((slot) {
              final time = slot['start_time'] as String;
              final available = slot['available'] as bool;
              final isSelected = _selectedTime == time;
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return ChoiceChip(
                label: Text(time),
                selected: isSelected,
                onSelected: available ? (_) => setState(() => _selectedTime = time) : null,
                backgroundColor: !available
                    ? (isDark ? AppColors.neutral800 : AppColors.neutral200)
                    : (isDark ? AppColors.cardDark : Colors.white),
                selectedColor: AppColors.primary.withValues(alpha: isDark ? 0.3 : 0.15),
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primary
                      : available
                          ? (isDark ? AppColors.neutral600 : AppColors.neutral300)
                          : Colors.transparent,
                  width: isSelected ? 2 : 1,
                ),
                labelStyle: TextStyle(
                  color: !available
                      ? (isDark ? AppColors.neutral600 : AppColors.neutral400)
                      : isSelected
                          ? AppColors.primary
                          : (isDark ? AppColors.neutral200 : AppColors.neutral800),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  decoration: !available ? TextDecoration.lineThrough : null,
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: AppSizes.xl),
        Row(
          children: [
            Expanded(
              child: AppButton(
                text: 'Geri',
                onPressed: () => setState(() => _step = 1),
                variant: AppButtonVariant.outlined,
              ),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: AppButton(
                text: 'Devam',
                onPressed: _selectedTime != null ? () => setState(() => _step = 3) : null,
              ),
            ),
          ],
        ),
        if (_selectedTime == null && _availableSlots.isNotEmpty) ...[
          const SizedBox(height: AppSizes.sm),
          Text(
            'Devam etmek için bir saat seçin',
            style: context.textTheme.bodySmall?.copyWith(color: AppColors.warning),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildConfirmStep(BuildContext context, BusinessDetailModel detail) {
    final selectedService = detail.services.where((s) => s.id == _selectedServiceId).firstOrNull;
    final selectedStaff = _selectedStaffId != null
        ? detail.staff.where((s) => s.id == _selectedStaffId).firstOrNull
        : null;

    return ListView(
      key: const ValueKey('step3'),
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        Text('Randevu Özeti', style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSizes.xs),
        Text(
          'Bilgileri kontrol edip onaylayın',
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: AppSizes.lg),
        AppCard(
          child: Column(
            children: [
              _SummaryRow(icon: Icons.store_rounded, label: 'İşletme', value: detail.businessName),
              const Divider(height: 1),
              if (selectedService != null) ...[
                _SummaryRow(icon: Icons.design_services_rounded, label: 'Hizmet', value: selectedService.name),
                const Divider(height: 1),
              ],
              if (selectedStaff != null) ...[
                _SummaryRow(icon: Icons.person_rounded, label: 'Personel', value: selectedStaff.fullName),
                const Divider(height: 1),
              ],
              _SummaryRow(
                icon: Icons.calendar_today_rounded,
                label: 'Tarih',
                value: DateFormat('d MMMM yyyy, EEEE', 'tr_TR').format(_selectedDate),
              ),
              const Divider(height: 1),
              _SummaryRow(icon: Icons.schedule_rounded, label: 'Saat', value: _selectedTime ?? '-'),
              if (selectedService != null) ...[
                const Divider(height: 1),
                _SummaryRow(
                  icon: Icons.payments_rounded,
                  label: 'Ücret',
                  value: '${selectedService.price.toStringAsFixed(0)} ${AppStrings.currency}',
                  valueColor: AppColors.primary,
                  valueBold: true,
                ),
              ],
            ],
          ),
        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
        const SizedBox(height: AppSizes.xl),
        AppButton(
          text: 'Randevuyu Onayla',
          onPressed: _bookAppointment,
          isLoading: _booking,
          icon: Icons.check_circle_outline_rounded,
        ),
        const SizedBox(height: AppSizes.sm),
        AppButton(
          text: 'Geri Dön',
          onPressed: () => setState(() => _step = 2),
          variant: AppButtonVariant.text,
        ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  final int index;
  final int current;
  final String label;

  const _StepDot({required this.index, required this.current, required this.label});

  @override
  Widget build(BuildContext context) {
    final isActive = index <= current;
    final isDone = index < current;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.primary : Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: isActive ? Colors.white : context.colorScheme.onSurface.withValues(alpha: 0.5),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isActive ? AppColors.primary : context.colorScheme.onSurface.withValues(alpha: 0.5),
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool valueBold;

  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: isDark ? AppColors.neutral400 : AppColors.neutral500),
          const SizedBox(width: AppSizes.sm),
          Text(label, style: context.textTheme.bodyMedium?.copyWith(
            color: isDark ? AppColors.neutral400 : AppColors.neutral600,
          )),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: valueBold ? FontWeight.w700 : FontWeight.w600,
                color: valueColor ?? (isDark ? AppColors.neutral100 : AppColors.neutral900),
              ),
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
