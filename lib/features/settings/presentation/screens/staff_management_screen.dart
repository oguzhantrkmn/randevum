import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

final _staffListProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final response = await ref.read(apiClientProvider).get(ApiConstants.staff);
  return response.data['data'] as List;
});

class StaffManagementScreen extends ConsumerWidget {
  const StaffManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffAsync = ref.watch(_staffListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.staffManagement),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () => _showAddStaffDialog(context, ref),
          ),
        ],
      ),
      body: staffAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, s) => const EmptyStateWidget(
          icon: Icons.error_outline,
          title: 'Personel listesi yüklenemedi',
        ),
        data: (staff) {
          if (staff.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.people_outline,
              title: 'Henüz personel yok',
              subtitle: 'İlk personelinizi ekleyin',
              buttonText: 'Personel Ekle',
              onButtonPressed: () => _showAddStaffDialog(context, ref),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.md),
            itemCount: staff.length,
            itemBuilder: (context, index) {
              final member = staff[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.sm),
                child: AppCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: context.colorScheme.secondaryContainer,
                        child: Text(
                          (member['full_name'] ?? 'P').toString().isNotEmpty
                              ? (member['full_name'] ?? 'P').toString().initials
                              : 'P',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: context.colorScheme.secondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(member['full_name'] ?? '', style: context.textTheme.titleMedium),
                            Text(member['email'] ?? '', style: context.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: AppSizes.xs),
                        decoration: BoxDecoration(
                          color: context.colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                        ),
                        child: Text(
                          member['role'] == 'admin' ? 'Admin' : 'Personel',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colorScheme.secondary,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        onPressed: () async {
                          try {
                            await ref.read(apiClientProvider).delete('${ApiConstants.staff}/${member['id']}');
                            ref.invalidate(_staffListProvider);
                            if (context.mounted) context.showSuccessSnackBar('Personel silindi');
                          } catch (e) {
                            if (context.mounted) context.showSnackBar('Hata: $e', isError: true);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddStaffDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Personel Ekle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: nameController,
                hint: 'Ad Soyad',
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: AppSizes.md),
              AppTextField(
                controller: emailController,
                hint: 'E-posta',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: AppSizes.md),
              AppTextField(
                controller: passwordController,
                hint: 'Şifre',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ref.read(apiClientProvider).post(ApiConstants.staff, data: {
                  'full_name': nameController.text.trim(),
                  'email': emailController.text.trim(),
                  'password': passwordController.text,
                  'role': 'staff',
                });
                ref.invalidate(_staffListProvider);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) context.showSuccessSnackBar('Personel eklendi');
              } catch (e) {
                if (context.mounted) context.showSnackBar('Hata: $e', isError: true);
              }
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }
}
