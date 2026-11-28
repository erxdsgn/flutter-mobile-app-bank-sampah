import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../core/app_colors.dart';
import '../../../../services/api_service.dart';
import '../../../../widgets/app_text_field.dart';
import '../../../../widgets/primary_app_bar.dart';
import '../../../../widgets/primary_button.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _hasMinLength = false;
  bool _isPasswordMatch = false;

  @override
  void initState() {
    super.initState();
    _newPasswordController.addListener(_checkPasswordState);
    _confirmPasswordController.addListener(_checkPasswordState);
  }

  void _checkPasswordState() {
    final newPass = _newPasswordController.text;
    final confirmPass = _confirmPasswordController.text;
    setState(() {
      _hasMinLength = newPass.length >= 8;
      _isPasswordMatch = newPass.isNotEmpty && newPass == confirmPass;
    });
  }

  @override
  void dispose() {
    _newPasswordController.removeListener(_checkPasswordState);
    _confirmPasswordController.removeListener(_checkPasswordState);
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitUpdate() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final bodyData = {
        'current_password': _currentPasswordController.text,
        'new_password': _newPasswordController.text,
        'new_password_confirmation': _confirmPasswordController.text,
      };

      final response = await ApiService.post(
        'change-password',
        body: jsonEncode(bodyData),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? "Password berhasil diperbarui!"),
            backgroundColor: AppColors.primary,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Gagal mengubah password'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Koneksi error: $e"),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Widget _buildRequirementItem(String text, bool isMet) {
    return Row(
      children: [
        Icon(
          isMet ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 16,
          color: isMet ? AppColors.primary : AppColors.muted,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            color: isMet ? AppColors.textDark : AppColors.muted,
            fontWeight: isMet ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: const PrimaryAppBar(
        title: "Ubah Password",
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.55),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Input Password Saat Ini
                  AppTextField(
                    label: "Password Saat Ini",
                    hint: "Masukkan password saat ini",
                    controller: _currentPasswordController,
                    isPassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Password saat ini tidak boleh kosong";
                      }
                      return null;
                    },
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border.withValues(alpha: 0.45),
                    ),
                  ),

                  // Input Password Baru
                  AppTextField(
                    label: "Password Baru",
                    hint: "Minimal 8 karakter",
                    controller: _newPasswordController,
                    isPassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Password baru tidak boleh kosong";
                      }
                      if (value.length < 8) {
                        return "Password minimal 8 karakter";
                      }
                      if (value == _currentPasswordController.text) {
                        return "Password baru harus berbeda dari yang lama";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Input Konfirmasi Password
                  AppTextField(
                    label: "Konfirmasi Password Baru",
                    hint: "Ulangi password baru",
                    controller: _confirmPasswordController,
                    isPassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Konfirmasi password tidak boleh kosong";
                      }
                      if (value != _newPasswordController.text) {
                        return "Konfirmasi password tidak cocok";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Indikator Syarat Password Sederhana
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceGrey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        _buildRequirementItem(
                          "Minimal 8 karakter",
                          _hasMinLength,
                        ),
                        const SizedBox(height: 6),
                        _buildRequirementItem(
                          "Konfirmasi password cocok",
                          _isPasswordMatch,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tombol Update
                  PrimaryButton(
                    text: "Simpan Password",
                    isLoading: _isLoading,
                    onPressed: _submitUpdate,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}