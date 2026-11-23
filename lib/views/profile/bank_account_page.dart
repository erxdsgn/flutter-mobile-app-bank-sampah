import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../services/api_service.dart';
import '../../widgets/app_dropdown_field.dart';
import '../../widgets/primary_app_bar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/skeleton_box.dart';

class BankAccountPage extends StatefulWidget {
  const BankAccountPage({super.key});

  @override
  State<BankAccountPage> createState() => _BankAccountPageState();
}

class _BankAccountPageState extends State<BankAccountPage> {
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = true;
  bool _isSaving = false;

  String _currentUsername = '';
  String _currentEmail = '';
  String _currentNama = '';
  String _statusRekening = 'unverified';

  String? _selectedBank;
  final TextEditingController _nomorRekeningController = TextEditingController();
  final TextEditingController _namaPemilikController = TextEditingController();

  final List<String> _bankOptions = [
    'Bank BCA',
    'Bank BRI',
    'Bank Mandiri',
    'Bank BNI',
    'Bank BSI',
    'GoPay',
    'OVO',
    'DANA',
    'ShopeePay',
    'LinkAja',
  ];

  @override
  void initState() {
    super.initState();
    _loadBankAccountData();
  }

  @override
  void dispose() {
    _nomorRekeningController.dispose();
    _namaPemilikController.dispose();
    super.dispose();
  }

  Future<void> _loadBankAccountData() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final response = await ApiService.get('me');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'];
        final profil = data['profil'] ?? {};

        _currentUsername = data['username'] ?? prefs.getString('username') ?? '';
        _currentEmail = data['email'] ?? prefs.getString('email') ?? '';
        _currentNama = profil['nama'] ?? '';
        _statusRekening = profil['status_rekening']?.toString() ?? 'unverified';

        final bankExisting =
            profil['nama_bank_ewallet']?.toString().trim() ?? '';
        final noRekExisting =
            profil['nomor_rekening']?.toString().trim() ?? '';
        final namaPemilikExisting =
            profil['nama_pemilik_rekening']?.toString().trim() ?? '';

        setState(() {
          if (bankExisting.isNotEmpty && bankExisting != 'null') {
            if (_bankOptions.contains(bankExisting)) {
              _selectedBank = bankExisting;
            } else {
              _bankOptions.add(bankExisting);
              _selectedBank = bankExisting;
            }
          } else {
            _selectedBank = null;
          }

          _nomorRekeningController.text =
              (noRekExisting != 'null') ? _stripNonDigits(noRekExisting) : '';
          _namaPemilikController.text =
              (namaPemilikExisting.isNotEmpty && namaPemilikExisting != 'null')
                  ? namaPemilikExisting
                  : _currentNama;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Error load bank data: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _stripNonDigits(String raw) => raw.replaceAll(RegExp(r'\D'), '');

  int _maxDigitsForBank(String? bank) {
    if (bank == null || bank.isEmpty) return 16;
    final ewallet = ['GoPay', 'OVO', 'DANA', 'ShopeePay', 'LinkAja'];
    if (ewallet.contains(bank)) return 13;
    return 16;
  }

  Future<void> _saveBankAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final payload = {
        'username': _currentUsername,
        'email': _currentEmail,
        'nama': _currentNama,
        'nama_bank_ewallet': _selectedBank ?? '',
        'nomor_rekening': _stripNonDigits(_nomorRekeningController.text),
        'nama_pemilik_rekening': _namaPemilikController.text.trim(),
      };

      final response = await ApiService.put(
        'update-profile',
        body: jsonEncode(payload),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 && data['status'] == 'success') {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('nama_bank_ewallet', _selectedBank ?? '');
        await prefs.setString(
          'nomor_rekening',
          _stripNonDigits(_nomorRekeningController.text),
        );
        await prefs.setString(
          'nama_pemilik_rekening',
          _namaPemilikController.text.trim(),
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data rekening berhasil diperbarui!"),
            backgroundColor: AppColors.primary,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? "Gagal menyimpan data rekening"),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Koneksi error: $e"),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: const PrimaryAppBar(
        title: "Rekening Bank Tujuan",
        automaticallyImplyLeading: true,
      ),
      body: _isLoading
          ? _buildSkeleton()
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildBankCardHeader(),
                    const SizedBox(height: 16),
                    _buildWarningBanner(),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.border.withValues(alpha: 0.7),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.text.withValues(alpha: 0.03),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ===== Dropdown Bank / E-Wallet Modern =====
                          AppDropdownField<String>(
                            label: "Pilih Bank / E-Wallet",
                            hint: "Pilih Bank atau E-Wallet",
                            value: _selectedBank,
                            items: _bankOptions,
                            onChanged: (val) {
                              setState(() {
                                _selectedBank = val;
                                final max = _maxDigitsForBank(val);
                                final digits = _stripNonDigits(
                                  _nomorRekeningController.text,
                                );
                                if (digits.length > max) {
                                  final truncated = digits.substring(0, max);
                                  final spaced =
                                      Formatters.rekening(truncated);
                                  _nomorRekeningController.value =
                                      TextEditingValue(
                                    text: spaced,
                                    selection: TextSelection.collapsed(
                                      offset: spaced.length,
                                    ),
                                  );
                                }
                              });
                            },
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Pilih jenis bank atau e-wallet";
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // ===== Nomor Rekening =====
                          const Text(
                            "Nomor Rekening / HP",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _nomorRekeningController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              _SpacedRekeningFormatter(
                                maxDigits: _maxDigitsForBank(_selectedBank),
                              ),
                            ],
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textDark,
                              letterSpacing: 0.5,
                            ),
                            decoration: _inputDecoration(
                              hint: "Contoh: 8899  2020  1772",
                            ),
                            onChanged: (_) => setState(() {}),
                            validator: (val) {
                              final digits = _stripNonDigits(val ?? '');
                              if (digits.isEmpty) {
                                return "Nomor rekening wajib diisi";
                              }
                              final max = _maxDigitsForBank(_selectedBank);
                              if (digits.length < 6) {
                                return "Nomor rekening minimal 6 digit";
                              }
                              if (digits.length > max) {
                                return "Nomor rekening maksimal $max digit";
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // ===== Nama Pemilik =====
                          const Text(
                            "Nama Pemilik Rekening",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _namaPemilikController,
                            textCapitalization: TextCapitalization.characters,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textDark,
                            ),
                            decoration: _inputDecoration(
                              hint: "Nama sesuai rekening",
                            ),
                            onChanged: (_) => setState(() {}),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return "Nama pemilik rekening wajib diisi";
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 24),
                          PrimaryButton(
                            text: "Simpan Perubahan",
                            isLoading: _isSaving,
                            onPressed: _isSaving ? null : _saveBankAccount,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBankCardHeader() {
    final bank = (_selectedBank != null && _selectedBank!.isNotEmpty)
        ? _selectedBank!
        : 'Belum Terdaftar';

    final rawNoRek = _nomorRekeningController.text.trim();
    final noRekFormatted = Formatters.rekening(rawNoRek);

    final rawNama = _namaPemilikController.text.trim();
    final nama = rawNama.isNotEmpty
        ? rawNama.toUpperCase()
        : (_currentNama.isNotEmpty ? _currentNama.toUpperCase() : '-');

    final isTerverifikasi = _statusRekening.toLowerCase() == 'verified' ||
        _statusRekening.toLowerCase() == 'active' ||
        _statusRekening.toLowerCase() == 'terverifikasi';

    final isEwallet = bank.contains('GoPay') ||
        bank.contains('OVO') ||
        bank.contains('DANA') ||
        bank.contains('ShopeePay') ||
        bank.contains('LinkAja');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDark,
            AppColors.primary,
            AppColors.primaryLight,
          ],
          stops: [0.0, 0.62, 1.0],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            // Ornamen lingkaran modern di latar belakang kartu
            Positioned(
              right: -28,
              top: -32,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              right: 36,
              bottom: -48,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.14),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 14,
              child: Icon(
                isEwallet
                    ? Icons.account_balance_wallet_rounded
                    : Icons.credit_card_rounded,
                size: 74,
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),

            // Konten Utama Kartu
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "REKENING TERDAFTAR",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isTerverifikasi
                              ? AppColors.accent.withValues(alpha: 0.26)
                              : Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isTerverifikasi
                                  ? Icons.verified_rounded
                                  : Icons.schedule_rounded,
                              color: Colors.white,
                              size: 13,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              isTerverifikasi
                                  ? "Terverifikasi"
                                  : "Belum Terverifikasi",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isEwallet
                              ? Icons.account_balance_wallet_rounded
                              : Icons.account_balance_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          bank,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    noRekFormatted,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "a.n. $nama",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.warningText.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: AppColors.warningText,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.info_rounded, color: Colors.white, size: 13),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.warningText,
                  height: 1.4,
                ),
                children: const [
                  TextSpan(text: "Pastikan nama pada pemilik rekening "),
                  TextSpan(
                    text: "sama persis",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text:
                        " dengan nama akun Anda untuk kelancaran penarikan saldo sampah.",
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.hint, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      filled: true,
      fillColor: AppColors.surfaceGrey,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
    );
  }

  Widget _buildSkeleton() {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: double.infinity, height: 168, borderRadius: 22),
          SizedBox(height: 16),
          SkeletonBox(width: double.infinity, height: 60, borderRadius: 14),
          SizedBox(height: 20),
          SkeletonBox(width: double.infinity, height: 300, borderRadius: 20),
        ],
      ),
    );
  }
}

class _SpacedRekeningFormatter extends TextInputFormatter {
  final int maxDigits;

  const _SpacedRekeningFormatter({this.maxDigits = 16});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');

    if (digits.length > maxDigits) {
      digits = digits.substring(0, maxDigits);
    }

    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write('  ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();

    final oldDigitsBeforeCursor = newValue.text
        .substring(
          0,
          newValue.selection.baseOffset.clamp(0, newValue.text.length),
        )
        .replaceAll(RegExp(r'\D'), '')
        .length;

    int newOffset = 0;
    int digitCount = 0;
    while (newOffset < formatted.length && digitCount < oldDigitsBeforeCursor) {
      if (RegExp(r'\d').hasMatch(formatted[newOffset])) digitCount++;
      newOffset++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }
}