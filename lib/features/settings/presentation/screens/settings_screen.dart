import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/avatar_picker.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isUploading = false;

  Future<void> _pickAndUploadAvatar() async {
    final file = await AvatarPicker.showImageSourceDialog(context);
    if (file == null) return;

    setState(() => _isUploading = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.uploadFile(
        ApiConstants.uploadAvatar,
        filePath: file.path,
        fieldName: 'avatar',
      );
      await ref.read(authProvider.notifier).refreshUser();
      if (mounted) context.showSuccessSnackBar('Profil fotoğrafı güncellendi');
    } catch (e) {
      if (mounted) context.showSnackBar('Fotoğraf yüklenemedi', isError: true);
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          // Profile header with avatar
          Center(
            child: Column(
              children: [
                AvatarPicker(
                  avatarUrl: user?.avatarUrl,
                  initials: user?.fullName.isNotEmpty == true
                      ? user!.fullName[0].toUpperCase()
                      : '?',
                  radius: 44,
                  isUploading: _isUploading,
                  onTap: _pickAndUploadAvatar,
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  user?.fullName ?? '',
                  style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (user?.businessName != null)
                  Text(
                    user!.businessName!,
                    style: context.textTheme.bodyMedium?.copyWith(color: AppColors.neutral500),
                  ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: AppSizes.lg),

          // Business section
          Text('İŞLETME', style: context.textTheme.labelMedium?.copyWith(letterSpacing: 1.2))
              .animate().fadeIn(duration: 300.ms),
          const SizedBox(height: AppSizes.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.store_outlined,
                  title: AppStrings.businessInfo,
                  onTap: () => context.go('/settings/business-info'),
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTile(
                  icon: Icons.schedule_outlined,
                  title: AppStrings.workingHours,
                  onTap: () => context.go('/settings/working-hours'),
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTile(
                  icon: Icons.people_outline,
                  title: AppStrings.staffManagement,
                  onTap: () => context.go('/settings/staff'),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms, duration: 300.ms),
          const SizedBox(height: AppSizes.lg),

          // App section
          Text('UYGULAMA', style: context.textTheme.labelMedium?.copyWith(letterSpacing: 1.2))
              .animate().fadeIn(delay: 200.ms, duration: 300.ms),
          const SizedBox(height: AppSizes.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                    color: context.colorScheme.primary,
                  ),
                  title: Text(AppStrings.darkMode, style: context.textTheme.titleMedium),
                  trailing: Switch.adaptive(
                    value: isDark,
                    activeTrackColor: context.colorScheme.primary,
                    onChanged: (_) {
                      ref.read(themeProvider.notifier).toggleTheme();
                    },
                  ),
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTile(
                  icon: Icons.language_outlined,
                  title: AppStrings.language,
                  subtitle: 'Türkçe',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTile(
                  icon: Icons.notifications_outlined,
                  title: AppStrings.notifications,
                  onTap: () {},
                ),
              ],
            ),
          ).animate().fadeIn(delay: 300.ms, duration: 300.ms),
          const SizedBox(height: AppSizes.lg),

          // Account section
          Text('HESAP', style: context.textTheme.labelMedium?.copyWith(letterSpacing: 1.2))
              .animate().fadeIn(delay: 400.ms, duration: 300.ms),
          const SizedBox(height: AppSizes.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: Text(
                AppStrings.logout,
                style: context.textTheme.titleMedium?.copyWith(color: Colors.red),
              ),
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Çıkış Yap'),
                    content: const Text('Çıkış yapmak istediğinize emin misiniz?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('İptal'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Çıkış Yap', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                }
              },
            ),
          ).animate().fadeIn(delay: 500.ms, duration: 300.ms),
          const SizedBox(height: AppSizes.xl),

          // Version
          Center(
            child: Text(
              '${AppStrings.appName} v1.0.0',
              style: context.textTheme.bodySmall,
            ),
          ).animate().fadeIn(delay: 600.ms, duration: 300.ms),
          const SizedBox(height: AppSizes.xxl),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)),
      onTap: onTap,
    );
  }
}
