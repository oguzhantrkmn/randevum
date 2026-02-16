import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_card.dart';

final _adminStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final apiClient = ref.read(apiClientProvider);
  final response = await apiClient.get(ApiConstants.adminStats);
  return Map<String, dynamic>.from(response.data['data']);
});

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(_adminStatsProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(_adminStatsProvider.future),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                      ),
                      child: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.error, size: 24),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Text(
                      'Admin Panel',
                      style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms),
                const SizedBox(height: AppSizes.xs),
                Text(
                  'Platform genel bakış',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ).animate().fadeIn(delay: 100.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.xl),

                statsAsync.when(
                  data: (stats) => _buildStatsGrid(context, stats),
                  loading: () => const Padding(
                    padding: EdgeInsets.all(AppSizes.xxl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => Padding(
                    padding: const EdgeInsets.all(AppSizes.xl),
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.error),
                        const SizedBox(height: AppSizes.md),
                        Text('Veriler yüklenemedi', style: context.textTheme.bodyLarge),
                        const SizedBox(height: AppSizes.sm),
                        TextButton.icon(
                          onPressed: () => ref.invalidate(_adminStatsProvider),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text(AppStrings.retry),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, Map<String, dynamic> stats) {
    final items = [
      _StatItem(AppStrings.totalTenants, '${stats['total_tenants'] ?? 0}', Icons.store_rounded, AppColors.primary),
      _StatItem(AppStrings.totalUsers, '${stats['total_users'] ?? 0}', Icons.people_rounded, AppColors.info),
      _StatItem(AppStrings.totalCustomers, '${stats['total_customers'] ?? 0}', Icons.person_rounded, AppColors.success),
      _StatItem('İşletme Sahipleri', '${stats['total_businesses'] ?? 0}', Icons.business_rounded, AppColors.warning),
      _StatItem(AppStrings.totalAppointments, '${stats['total_appointments'] ?? 0}', Icons.calendar_today_rounded, AppColors.primaryLight),
      _StatItem('Bugünkü Randevular', '${stats['today_appointments'] ?? 0}', Icons.today_rounded, AppColors.error),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSizes.md,
        mainAxisSpacing: AppSizes.md,
        childAspectRatio: 1.4,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return AppCard(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                  ),
                  child: Icon(item.icon, color: item.color, size: 20),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.value,
                      style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      item.label,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: Duration(milliseconds: 100 * index), duration: 400.ms).slideY(
              begin: 0.1,
              end: 0,
              delay: Duration(milliseconds: 100 * index),
              duration: 400.ms,
            );
      },
    );
  }
}

class _StatItem {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  _StatItem(this.label, this.value, this.icon, this.color);
}
