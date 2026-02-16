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

class CustomerProfileScreen extends ConsumerStatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  ConsumerState<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends ConsumerState<CustomerProfileScreen> {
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
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final themeMode = ref.watch(themeProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.profile,
                style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: AppSizes.lg),

              AppCard(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.lg),
                  child: Column(
                    children: [
                      AvatarPicker(
                        avatarUrl: user?.avatarUrl,
                        initials: user?.fullName.isNotEmpty == true
                            ? user!.fullName[0].toUpperCase()
                            : '?',
                        radius: 48,
                        isUploading: _isUploading,
                        onTap: _pickAndUploadAvatar,
                      ),
                      const SizedBox(height: AppSizes.md),
                      Text(
                        user?.fullName ?? '-',
                        style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (user?.email != null) ...[
                        const SizedBox(height: 4),
                        Text(user!.email, style: context.textTheme.bodyMedium?.copyWith(color: AppColors.neutral500)),
                      ],
                      if (user?.cityName != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.location_on_outlined, size: 16, color: AppColors.neutral400),
                            const SizedBox(width: 4),
                            Text(
                              '${user?.districtName ?? ''} / ${user?.cityName ?? ''}',
                              style: context.textTheme.bodySmall?.copyWith(color: AppColors.neutral500),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
              const SizedBox(height: AppSizes.lg),

              AppCard(
                child: SwitchListTile(
                  title: const Text(AppStrings.darkMode),
                  secondary: Icon(
                    themeMode == ThemeMode.dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: AppColors.primary,
                  ),
                  value: themeMode == ThemeMode.dark,
                  onChanged: (v) {
                    ref.read(themeProvider.notifier).toggleTheme();
                  },
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
              const SizedBox(height: AppSizes.lg),

              AppCard(
                child: ListTile(
                  leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                  title: Text(
                    AppStrings.logout,
                    style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w600),
                  ),
                  onTap: () async {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) {
                      context.go('/login');
                    }
                  },
                ),
              ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}
