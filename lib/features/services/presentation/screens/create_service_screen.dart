import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/repositories/service_repository.dart';
import 'services_screen.dart';

class CreateServiceScreen extends ConsumerStatefulWidget {
  const CreateServiceScreen({super.key});

  @override
  ConsumerState<CreateServiceScreen> createState() => _CreateServiceScreenState();
}

class _CreateServiceScreenState extends ConsumerState<CreateServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _durationController = TextEditingController(text: '30');
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createService() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(serviceRepositoryProvider).createService({
        'name': _nameController.text.trim(),
        'duration': int.parse(_durationController.text.trim()),
        'price': double.parse(_priceController.text.trim()),
        'description': _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      });
      ref.invalidate(servicesListProvider);
      if (mounted) {
        context.showSuccessSnackBar('Hizmet eklendi');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar('Hizmet eklenemedi', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.newService),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSizes.lg),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMD),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSizes.sm),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                        ),
                        child: const Icon(Icons.design_services_rounded, color: AppColors.primary),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Yeni Hizmet Ekle', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text(
                              'Müşterilerinize sunduğunuz hizmeti tanımlayın',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms),
                const SizedBox(height: AppSizes.xl),

                AppTextField(
                  controller: _nameController,
                  label: AppStrings.serviceName,
                  hint: 'Örn: Saç Kesimi, Manikür, Diyet Danışmanlığı',
                  prefixIcon: Icons.label_outline,
                  textInputAction: TextInputAction.next,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Hizmet adı gerekli' : null,
                ).animate().fadeIn(delay: 100.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.md),

                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _durationController,
                        label: AppStrings.duration,
                        hint: '30',
                        prefixIcon: Icons.schedule_outlined,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Süre gerekli';
                          final dur = int.tryParse(v.trim());
                          if (dur == null || dur <= 0) return 'Geçersiz süre';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: AppTextField(
                        controller: _priceController,
                        label: AppStrings.price,
                        hint: '150',
                        prefixIcon: Icons.payments_outlined,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Fiyat gerekli';
                          final price = double.tryParse(v.trim());
                          if (price == null || price < 0) return 'Geçersiz fiyat';
                          return null;
                        },
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 200.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.md),

                // Quick duration buttons
                Wrap(
                  spacing: AppSizes.sm,
                  children: [15, 30, 45, 60, 90, 120].map((d) {
                    final isSelected = _durationController.text == d.toString();
                    return ChoiceChip(
                      label: Text('$d dk'),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() {
                          _durationController.text = d.toString();
                        });
                      },
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.primary,
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ).animate().fadeIn(delay: 250.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.md),

                AppTextField(
                  controller: _descriptionController,
                  label: 'Açıklama (opsiyonel)',
                  hint: 'Hizmet hakkında kısa bir açıklama...',
                  prefixIcon: Icons.description_outlined,
                  maxLines: 3,
                ).animate().fadeIn(delay: 300.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.xl),

                AppButton(
                  text: 'Hizmeti Kaydet',
                  onPressed: _createService,
                  isLoading: _isLoading,
                  icon: Icons.check_circle_outline,
                ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
                const SizedBox(height: AppSizes.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
