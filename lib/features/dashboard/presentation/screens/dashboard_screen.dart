import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/dashboard_stats.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        ref.invalidate(dashboardStatsProvider);
        ref.invalidate(upcomingAppointmentsProvider);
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
    final authState = ref.watch(authProvider);
    final statsAsync = ref.watch(dashboardStatsProvider);
    final appointmentsAsync = ref.watch(upcomingAppointmentsProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          ref.invalidate(upcomingAppointmentsProvider);
        },
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.lg,
                    AppSizes.lg,
                    AppSizes.lg,
                    AppSizes.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Merhaba, ${authState.user?.fullName.isNotEmpty == true ? authState.user!.fullName.split(' ').first : 'Kullanıcı'} 👋',
                                  style: context.textTheme.headlineMedium,
                                ),
                                const SizedBox(height: AppSizes.xs),
                                Text(
                                  DateHelpers.formatFullDate(DateTime.now()),
                                  style: context.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: context.colorScheme.primaryContainer,
                            child: Text(
                              authState.user?.fullName.isNotEmpty == true
                                  ? authState.user!.fullName.initials
                                  : 'U',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: context.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: -0.1, end: 0, duration: 400.ms),
                ),
              ),
            ),

            // Stats Grid
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.md),
                child: statsAsync.when(
                  loading: () => _buildStatsGridSkeleton(),
                  error: (_, __) => _buildStatsErrorCard(context),
                  data: (stats) => _buildStatsGrid(context, stats),
                ),
              ),
            ),

            // Upcoming Appointments Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.lg,
                  AppSizes.md,
                  AppSizes.lg,
                  AppSizes.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.upcomingAppointments,
                      style: context.textTheme.headlineSmall,
                    ),
                    TextButton(
                      onPressed: () => context.go('/appointments'),
                      child: const Text('Tümünü Gör'),
                    ),
                  ],
                ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
              ),
            ),

            // Upcoming Appointments List
            appointmentsAsync.when(
              loading: () => SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
                  child: Column(
                    children: List.generate(
                      3,
                      (_) => const Padding(
                        padding: EdgeInsets.only(bottom: AppSizes.sm),
                        child: SkeletonLoading(height: 88),
                      ),
                    ),
                  ),
                ),
              ),
              error: (_, __) => const SliverToBoxAdapter(
                child: EmptyStateWidget(
                  icon: Icons.error_outline,
                  title: 'Veriler yüklenemedi',
                  subtitle: 'Lütfen tekrar deneyin',
                ),
              ),
              data: (appointments) {
                if (appointments.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: EmptyStateWidget(
                      icon: Icons.event_available,
                      title: 'Bugün randevu yok',
                      subtitle:
                          'Yeni bir randevu oluşturmak için + butonuna tıklayın',
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final appt = appointments[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.md,
                          vertical: AppSizes.xs,
                        ),
                        child: AppCard(
                          onTap: () => context.go('/appointments/${appt.id}'),
                          child: Row(
                            children: [
                              Container(
                                width: 56,
                                padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
                                decoration: BoxDecoration(
                                  color: context.colorScheme.primaryContainer.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(AppSizes.radiusMD),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      DateHelpers.formatTimeFromString(appt.startTime),
                                      style: context.textTheme.titleMedium?.copyWith(
                                        color: context.colorScheme.primary,
                                      ),
                                    ),
                                    Text(
                                      DateHelpers.formatTimeFromString(appt.endTime),
                                      style: context.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSizes.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      appt.customerName,
                                      style: context.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      appt.serviceName,
                                      style: context.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                status: appt.status,
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(
                            delay: Duration(milliseconds: 500 + (index * 100)),
                            duration: 300.ms,
                          )
                          .slideX(
                            begin: 0.05,
                            end: 0,
                            delay: Duration(milliseconds: 500 + (index * 100)),
                            duration: 300.ms,
                          );
                    },
                    childCount: appointments.length,
                  ),
                );
              },
            ),

            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, DashboardStats stats) {
    final items = [
      _StatItem(
        icon: Icons.calendar_today_rounded,
        label: AppStrings.todaysAppointments,
        value: '${stats.todayAppointments}',
        color: AppColors.primary,
        bgColor: AppColors.primaryContainer,
      ),
      _StatItem(
        icon: Icons.payments_outlined,
        label: AppStrings.dailyRevenue,
        value: '₺${stats.dailyRevenue.toStringAsFixed(0)}',
        color: AppColors.accent,
        bgColor: AppColors.accentContainer,
      ),
      _StatItem(
        icon: Icons.trending_up_rounded,
        label: AppStrings.monthlyRevenue,
        value: '₺${stats.monthlyRevenue.toStringAsFixed(0)}',
        color: AppColors.success,
        bgColor: AppColors.successLight,
      ),
      _StatItem(
        icon: Icons.person_off_outlined,
        label: AppStrings.noShowCount,
        value: '${stats.noShowCount}',
        color: AppColors.warning,
        bgColor: AppColors.warningLight,
      ),
    ];

    final crossAxisCount =
        MediaQuery.of(context).size.width >= AppSizes.tabletBreakpoint
            ? 3
            : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: AppSizes.sm,
        crossAxisSpacing: AppSizes.sm,
        childAspectRatio: 1.5,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: item.bgColor,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                ),
                child: Icon(item.icon, color: item.color, size: 20),
              ),
              const Spacer(),
              Text(
                item.value,
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                style: context.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(delay: Duration(milliseconds: 200 + (index * 100)))
            .scale(
              begin: const Offset(0.95, 0.95),
              end: const Offset(1, 1),
              delay: Duration(milliseconds: 200 + (index * 100)),
              duration: 400.ms,
            );
      },
    );
  }

  Widget _buildStatsGridSkeleton() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSizes.sm,
        crossAxisSpacing: AppSizes.sm,
        childAspectRatio: 1.5,
      ),
      itemCount: 4,
      itemBuilder: (_, __) => const SkeletonLoading(height: 120),
    );
  }

  Widget _buildStatsErrorCard(BuildContext context) {
    return _buildStatsGrid(context, DashboardStats());
  }
}

class _StatItem {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color bgColor;

  _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
  });
}
