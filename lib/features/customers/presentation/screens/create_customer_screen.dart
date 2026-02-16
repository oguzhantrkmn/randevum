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
import '../../data/repositories/customer_repository.dart';
import 'customers_screen.dart';

class CreateCustomerScreen extends ConsumerStatefulWidget {
  const CreateCustomerScreen({super.key});

  @override
  ConsumerState<CreateCustomerScreen> createState() => _CreateCustomerScreenState();
}

class _CreateCustomerScreenState extends ConsumerState<CreateCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _createCustomer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(customerRepositoryProvider).createCustomer({
        'first_name': _firstNameController.text.trim(),
        'last_name': _lastNameController.text.trim(),
        'phone': _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        'email': _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      });
      ref.invalidate(customersListProvider);
      if (mounted) {
        context.showSuccessSnackBar('Müşteri eklendi');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar('Müşteri eklenemedi', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.newCustomer),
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
                    color: AppColors.info.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMD),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSizes.sm),
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                        ),
                        child: const Icon(Icons.person_add_rounded, color: AppColors.info),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Yeni Müşteri Ekle', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text(
                              'Müşteri bilgilerini girin',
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

                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _firstNameController,
                        label: 'Ad',
                        hint: 'Müşteri adı',
                        prefixIcon: Icons.person_outline,
                        textInputAction: TextInputAction.next,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Ad gerekli' : null,
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: AppTextField(
                        controller: _lastNameController,
                        label: 'Soyad',
                        hint: 'Müşteri soyadı',
                        textInputAction: TextInputAction.next,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Soyad gerekli' : null,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 100.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.md),

                AppTextField(
                  controller: _phoneController,
                  label: '${AppStrings.phone} (opsiyonel)',
                  hint: '05XX XXX XX XX',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                ).animate().fadeIn(delay: 200.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.md),

                AppTextField(
                  controller: _emailController,
                  label: '${AppStrings.email} (opsiyonel)',
                  hint: 'ornek@email.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ).animate().fadeIn(delay: 300.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.md),

                AppTextField(
                  controller: _notesController,
                  label: '${AppStrings.notes} (opsiyonel)',
                  hint: 'Müşteri hakkında notlar...',
                  prefixIcon: Icons.notes_rounded,
                  maxLines: 3,
                ).animate().fadeIn(delay: 400.ms, duration: 300.ms),
                const SizedBox(height: AppSizes.xl),

                AppButton(
                  text: 'Müşteriyi Kaydet',
                  onPressed: _createCustomer,
                  isLoading: _isLoading,
                  icon: Icons.check_circle_outline,
                ).animate().fadeIn(delay: 500.ms, duration: 400.ms),
                const SizedBox(height: AppSizes.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
