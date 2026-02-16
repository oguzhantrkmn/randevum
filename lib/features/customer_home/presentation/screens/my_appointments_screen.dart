import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_badge.dart';

final _myAppointmentsProvider = StateNotifierProvider<_MyAppointmentsNotifier, _MyAppointmentsState>((ref) {
  return _MyAppointmentsNotifier(ref.read(apiClientProvider));
});

class _MyAppointmentsState {
  final List<Map<String, dynamic>> appointments;
  final bool isLoading;
  final String? error;

  _MyAppointmentsState({this.appointments = const [], this.isLoading = false, this.error});

  _MyAppointmentsState copyWith({
    List<Map<String, dynamic>>? appointments,
    bool? isLoading,
    String? error,
  }) {
    return _MyAppointmentsState(
      appointments: appointments ?? this.appointments,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class _MyAppointmentsNotifier extends StateNotifier<_MyAppointmentsState> {
  final ApiClient _apiClient;

  _MyAppointmentsNotifier(this._apiClient) : super(_MyAppointmentsState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await _apiClient.get(ApiConstants.myAppointments);
      final data = (response.data['data'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
      state = state.copyWith(appointments: data, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

class MyAppointmentsScreen extends ConsumerStatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  ConsumerState<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends ConsumerState<MyAppointmentsScreen> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        ref.read(_myAppointmentsProvider.notifier).load();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_myAppointmentsProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(_myAppointmentsProvider.notifier).load(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, AppSizes.sm),
                  child: Text(
                    AppStrings.myAppointments,
                    style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ).animate().fadeIn(duration: 400.ms),
                ),
              ),
              if (state.isLoading)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (state.appointments.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_today_outlined, size: 64,
                            color: context.colorScheme.onSurface.withValues(alpha: 0.3)),
                        const SizedBox(height: AppSizes.md),
                        Text('Henüz randevunuz yok',
                            style: context.textTheme.bodyLarge?.copyWith(
                              color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                            )),
                        const SizedBox(height: AppSizes.sm),
                        Text('Keşfet sekmesinden işletme bulup randevu alabilirsiniz',
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: context.colorScheme.onSurface.withValues(alpha: 0.4),
                            ),
                            textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(AppSizes.lg),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final apt = state.appointments[index];
                        return _AppointmentCard(appointment: apt)
                            .animate()
                            .fadeIn(delay: Duration(milliseconds: 50 * index), duration: 300.ms);
                      },
                      childCount: state.appointments.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Map<String, dynamic> appointment;

  const _AppointmentCard({required this.appointment});

  @override
  Widget build(BuildContext context) {
    final status = appointment['status'] as String? ?? 'pending';
    final date = appointment['appointment_date'] as String? ?? '';
    final startTime = appointment['start_time'] as String? ?? '';
    final serviceName = appointment['service_name'] as String? ?? '-';
    final businessName = appointment['business_name'] as String? ?? '-';
    final staffName = appointment['staff_name'] as String? ?? '';
    final price = appointment['price'];

    String formattedDate = date;
    try {
      final parsed = DateTime.parse(date);
      formattedDate = DateFormat('d MMM yyyy', 'tr_TR').format(parsed);
    } catch (_) {}

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.md),
      child: AppCard(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      businessName,
                      style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: AppSizes.sm),
              Row(
                children: [
                  const Icon(Icons.design_services_outlined, size: 16, color: AppColors.neutral400),
                  const SizedBox(width: 6),
                  Text(serviceName, style: context.textTheme.bodyMedium),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.neutral400),
                  const SizedBox(width: 6),
                  Text('$formattedDate  $startTime', style: context.textTheme.bodyMedium),
                ],
              ),
              if (staffName.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 16, color: AppColors.neutral400),
                    const SizedBox(width: 6),
                    Text(staffName, style: context.textTheme.bodyMedium),
                  ],
                ),
              ],
              if (price != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.payments_outlined, size: 16, color: AppColors.neutral400),
                    const SizedBox(width: 6),
                    Text(
                      '${double.tryParse(price.toString())?.toStringAsFixed(0) ?? price} ${AppStrings.currency}',
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
