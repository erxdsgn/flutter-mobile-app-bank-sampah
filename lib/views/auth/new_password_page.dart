import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/forgot_password_service.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import 'password_updated_page.dart';

class NewPasswordPage extends StatefulWidget {
  final String email;
  final String otp;
  const NewPasswordPage({
    super.key,
    required this.email,
    required this.otp,
  });

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passController = TextEditingController();
  final _confirmController = TextEditingController();

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _isLoading = false;

  @override
  void dispose() {
    _passController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _isLoading = true);

    final result = await ForgotPasswordService.resetPassword(
      email: widget.email,
      otp: widget.otp,
      password: _passController.text,
      passwordConfirmation: _confirmController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['statusCode'] == 200) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PasswordUpdatedPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal mengubah password.'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceGrey,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.text),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidateMode,
          child: Column(
            children: [
              const Text(
                "Perbarui Password",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Gunakan minimal 8 karakter untuk kata sandi baru",
                style: TextStyle(color: AppColors.subtitle, fontSize: 12),
              ),
              SizedBox(height: screenHeight * 0.025),
              Image.asset(
                'assets/images/NewPasswordPage.png',
                height: (screenHeight * 0.28).clamp(175.0, 220.0),
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Password Baru',
                hint: 'Password minimal 8...',
                controller: _passController,
                isPassword: true,
                maxLength: 32,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Wajib diisi";
                  if (v.length < 8) return "Minimal 8 karakter";
                  return null;
                },
              ),
              const SizedBox(height: 14),

              AppTextField(
                label: 'Konfirmasi Password',
                hint: 'Konfirmasi password...',
                controller: _confirmController,
                isPassword: true,
                maxLength: 32,
                textInputAction: TextInputAction.done,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Wajib diisi";
                  if (v != _passController.text) return "Password tidak sama";
                  return null;
                },
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                text: 'Konfirmasi',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}