import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../data/models/service_model.dart';
import '../../data/repositories/service_repository.dart';

final servicesListProvider = FutureProvider.autoDispose<List<ServiceModel>>((ref) async {
  return ref.read(serviceRepositoryProvider).getServices();
});

class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.services),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => context.go('/services/create'),
            tooltip: AppStrings.newService,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(servicesListProvider),
        child: servicesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                const SizedBox(height: AppSizes.md),
                Text('Hizmetler yüklenemedi', style: context.textTheme.bodyLarge),
                const SizedBox(height: AppSizes.sm),
                TextButton.icon(
                  onPressed: () => ref.invalidate(servicesListProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text(AppStrings.retry),
                ),
              ],
            ),
          ),
          data: (services) {
            if (services.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.design_services_outlined,
                title: 'Henüz hizmet eklenmemiş',
                subtitle: 'Müşterilerinizin randevu alabilmesi için hizmet ekleyin',
                buttonText: AppStrings.newService,
                onButtonPressed: () => context.go('/services/create'),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(AppSizes.md),
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                return _ServiceCard(
                  service: service,
                  onEdit: () async {
                    await _showEditDialog(context, ref, service);
                  },
                  onToggleActive: () async {
                    try {
                      await ref.read(serviceRepositoryProvider).updateService(
                        service.id,
                        {'is_active': !service.isActive},
                      );
                      ref.invalidate(servicesListProvider);
                    } catch (e) {
                      if (context.mounted) {
                        context.showSnackBar('Güncelleme başarısız', isError: true);
                      }
                    }
                  },
                  onDelete: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Hizmeti Sil'),
                        content: Text('${service.name} hizmetini silmek istediğinize emin misiniz?'),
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
                        await ref.read(serviceRepositoryProvider).deleteService(service.id);
                        ref.invalidate(servicesListProvider);
                        if (context.mounted) context.showSnackBar('Hizmet silindi');
                      } catch (e) {
                        if (context.mounted) context.showSnackBar('Silme başarısız', isError: true);
                      }
                    }
                  },
                ).animate().fadeIn(delay: Duration(milliseconds: 50 * index), duration: 300.ms);
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/services/create'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showEditDialog(BuildContext context, WidgetRef ref, ServiceModel service) async {
    final nameCtrl = TextEditingController(text: service.name);
    final durationCtrl = TextEditingController(text: service.duration.toString());
    final priceCtrl = TextEditingController(text: service.price.toStringAsFixed(0));
    final descCtrl = TextEditingController(text: service.description ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.editService),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: AppStrings.serviceName),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Hizmet adı gerekli' : null,
                ),
                const SizedBox(height: AppSizes.sm),
                TextFormField(
                  controller: durationCtrl,
                  decoration: const InputDecoration(labelText: AppStrings.duration, suffixText: 'dk'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || int.tryParse(v) == null ? 'Geçerli süre girin' : null,
                ),
                const SizedBox(height: AppSizes.sm),
                TextFormField(
                  controller: priceCtrl,
                  decoration: const InputDecoration(labelText: AppStrings.price, suffixText: AppStrings.currency),
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || double.tryParse(v) == null ? 'Geçerli fiyat girin' : null,
                ),
                const SizedBox(height: AppSizes.sm),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Açıklama (opsiyonel)'),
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
        await ref.read(serviceRepositoryProvider).updateService(service.id, {
          'name': nameCtrl.text.trim(),
          'duration': int.parse(durationCtrl.text),
          'price': double.parse(priceCtrl.text),
          'description': descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
        });
        ref.invalidate(servicesListProvider);
        if (context.mounted) context.showSnackBar('Hizmet güncellendi');
      } catch (e) {
        if (context.mounted) context.showSnackBar('Güncelleme başarısız', isError: true);
      }
    }
  }
}

class _ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

  const _ServiceCard({
    required this.service,
    required this.onEdit,
    required this.onToggleActive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.sm),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: service.isActive
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : AppColors.neutral200.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                  ),
                  child: Icon(
                    Icons.design_services_outlined,
                    color: service.isActive ? AppColors.primary : AppColors.neutral400,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: service.isActive ? null : AppColors.neutral400,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 14,
                              color: context.colorScheme.onSurface.withValues(alpha: 0.5)),
                          const SizedBox(width: 4),
                          Text('${service.duration} dk',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                              )),
                          const SizedBox(width: AppSizes.md),
                          if (!service.isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Pasif',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.warning),
                              ),
                            ),
                        ],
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
            if (service.description != null && service.description!.isNotEmpty) ...[
              const SizedBox(height: AppSizes.sm),
              Text(
                service.description!,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: AppSizes.sm),
            const Divider(height: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onToggleActive,
                  icon: Icon(
                    service.isActive ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 18,
                  ),
                  label: Text(service.isActive ? 'Pasife Al' : 'Aktif Et'),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                ),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text(AppStrings.edit),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                  label: const Text(AppStrings.delete, style: TextStyle(color: AppColors.error)),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
