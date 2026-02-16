import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/models/customer_model.dart';
import '../../data/repositories/customer_repository.dart';
import 'customers_screen.dart';

final _customerDetailProvider = FutureProvider.family.autoDispose<CustomerModel, String>((ref, id) async {
  return ref.read(customerRepositoryProvider).getCustomer(id);
});

class CustomerDetailScreen extends ConsumerWidget {
  final String customerId;
  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(_customerDetailProvider(customerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Müşteri Detayı'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          customerAsync.whenOrNull(
            data: (customer) => PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'edit') {
                  _showEditDialog(context, ref, customer);
                } else if (value == 'delete') {
                  _deleteCustomer(context, ref, customer);
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 20),
                      SizedBox(width: 8),
                      Text(AppStrings.edit),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                      const SizedBox(width: 8),
                      Text(AppStrings.delete, style: const TextStyle(color: AppColors.error)),
                    ],
                  ),
                ),
              ],
            ),
          ) ?? const SizedBox(),
        ],
      ),
      body: customerAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: AppSizes.md),
              Text('Müşteri bilgileri yüklenemedi', style: context.textTheme.bodyLarge),
              const SizedBox(height: AppSizes.sm),
              AppButton(
                text: AppStrings.retry,
                onPressed: () => ref.invalidate(_customerDetailProvider(customerId)),
                isFullWidth: false,
              ),
            ],
          ),
        ),
        data: (customer) => _buildContent(context, ref, customer),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, CustomerModel customer) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Profile header
          AppCard(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.md),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      customer.fullName.isNotEmpty ? customer.fullName[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),
                  Text(
                    customer.fullName,
                    style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: AppSizes.md),

          // Contact info
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('İletişim Bilgileri', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSizes.md),
                if (customer.phone != null && customer.phone!.isNotEmpty)
                  _InfoRow(icon: Icons.phone_outlined, label: 'Telefon', value: customer.phone!)
                else
                  _InfoRow(icon: Icons.phone_outlined, label: 'Telefon', value: 'Belirtilmemiş', isPlaceholder: true),
                const SizedBox(height: AppSizes.sm),
                if (customer.email != null && customer.email!.isNotEmpty)
                  _InfoRow(icon: Icons.email_outlined, label: 'E-posta', value: customer.email!)
                else
                  _InfoRow(icon: Icons.email_outlined, label: 'E-posta', value: 'Belirtilmemiş', isPlaceholder: true),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms, duration: 300.ms),
          const SizedBox(height: AppSizes.md),

          // Notes
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notlar', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSizes.sm),
                Text(
                  customer.notes != null && customer.notes!.isNotEmpty
                      ? customer.notes!
                      : 'Henüz not eklenmemiş',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: customer.notes != null && customer.notes!.isNotEmpty
                        ? null
                        : context.colorScheme.onSurface.withValues(alpha: 0.4),
                    fontStyle: customer.notes != null && customer.notes!.isNotEmpty
                        ? null
                        : FontStyle.italic,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 300.ms),
          const SizedBox(height: AppSizes.lg),

          // Actions
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: AppStrings.edit,
                  onPressed: () => _showEditDialog(context, ref, customer),
                  variant: AppButtonVariant.outlined,
                  icon: Icons.edit_outlined,
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: AppButton(
                  text: AppStrings.delete,
                  onPressed: () => _deleteCustomer(context, ref, customer),
                  variant: AppButtonVariant.outlined,
                  color: AppColors.error,
                  icon: Icons.delete_outline,
                ),
              ),
            ],
          ).animate().fadeIn(delay: 300.ms, duration: 300.ms),
          const SizedBox(height: AppSizes.lg),
        ],
      ),
    );
  }

  Future<void> _showEditDialog(BuildContext context, WidgetRef ref, CustomerModel customer) async {
    final firstNameCtrl = TextEditingController(text: customer.firstName);
    final lastNameCtrl = TextEditingController(text: customer.lastName);
    final phoneCtrl = TextEditingController(text: customer.phone ?? '');
    final emailCtrl = TextEditingController(text: customer.email ?? '');
    final notesCtrl = TextEditingController(text: customer.notes ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.editCustomer),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: firstNameCtrl,
                  decoration: const InputDecoration(labelText: 'Ad'),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Ad gerekli' : null,
                ),
                const SizedBox(height: AppSizes.sm),
                TextFormField(
                  controller: lastNameCtrl,
                  decoration: const InputDecoration(labelText: 'Soyad'),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Soyad gerekli' : null,
                ),
                const SizedBox(height: AppSizes.sm),
                TextFormField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Telefon'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppSizes.sm),
                TextFormField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'E-posta'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: AppSizes.sm),
                TextFormField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Notlar'),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(AppStrings.cancel)),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );

    if (result == true) {
      try {
        await ref.read(customerRepositoryProvider).updateCustomer(customerId, {
          'first_name': firstNameCtrl.text.trim(),
          'last_name': lastNameCtrl.text.trim(),
          'phone': phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
          'email': emailCtrl.text.trim().isEmpty ? null : emailCtrl.text.trim(),
          'notes': notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
        });
        ref.invalidate(_customerDetailProvider(customerId));
        ref.invalidate(customersListProvider);
        if (context.mounted) context.showSnackBar('Müşteri güncellendi');
      } catch (e) {
        if (context.mounted) context.showSnackBar('Güncelleme başarısız', isError: true);
      }
    }
  }

  Future<void> _deleteCustomer(BuildContext context, WidgetRef ref, CustomerModel customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Müşteriyi Sil'),
        content: Text('${customer.fullName} müşterisini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(AppStrings.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref.read(customerRepositoryProvider).deleteCustomer(customerId);
        ref.invalidate(customersListProvider);
        if (context.mounted) {
          context.showSnackBar('Müşteri silindi');
          context.pop();
        }
      } catch (e) {
        if (context.mounted) context.showSnackBar('Silme başarısız', isError: true);
      }
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isPlaceholder;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isPlaceholder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: AppSizes.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurface.withValues(alpha: 0.5),
            )),
            Text(
              value,
              style: context.textTheme.bodyLarge?.copyWith(
                fontWeight: isPlaceholder ? FontWeight.w400 : FontWeight.w500,
                fontStyle: isPlaceholder ? FontStyle.italic : null,
                color: isPlaceholder ? context.colorScheme.onSurface.withValues(alpha: 0.4) : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
