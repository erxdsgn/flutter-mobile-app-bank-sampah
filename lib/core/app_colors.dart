import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ===== WARNA UTAMA (Diambil & Disesuaikan dari Logo) =====
  static const Color primary = Color(0xFF46AE4B);      // Hijau daun utama (Header & tombol utama)
  static const Color primaryDark = Color(0xFF1FA34F);  // Hijau daun pekat (Kartu saldo & kontras)
  static const Color primaryLight = Color(0xFF6DC248); // Hijau daun cerah (Gradasi & highlight)
  static const Color accent = Color(0xFFA3D945);       // Hijau kekuningan segar (Aksen & badge/ikon)

  // ===== BACKGROUND & SURFACE (Lembut di Mata) =====
  static const Color surfaceTint = Color(0xFFF1F8E9);  // Hijau kekuningan sangat lembut (Banner & latar ikon)
  static const Color primarySoft = Color(0xFFDCEDC8);  // Soft lime-green (Pill navigasi aktif)
  static const Color surfaceGrey = Color(0xFFF7FAF5);  // Putih kehijauan bersih (Background halaman)

  // ===== BORDER & DIVIDER =====
  static const Color border = Color(0xFFDCE7D5);
  static const Color divider = Color(0xFFC8D8BE);
  static const Color neutralLight = Color(0xFFEEF4EA);

  // ===== TEXT =====
  static const Color text = Color(0xFF17291A);
  static const Color textDark = Color(0xFF253D28);
  static const Color subtitle = Color(0xFF566B59);
  static const Color hint = Color(0xFF8A9E8D);
  static const Color muted = subtitle;

  // ===== STATUS =====
  static const Color danger = Color(0xFFE04848);
  static const Color warningBg = Color(0xFFFEF3D6);
  static const Color warningText = Color(0xFFA66008);
  static const Color avatarBorder = border;

  // ===== COMPATIBILITY =====
  static const Color green = primaryLight;

  // ===== GRADASI LOGO (Opsional untuk Banner / Card) =====
  static const LinearGradient logoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      accent,
      primaryLight,
      primary,
      primaryDark,
    ],
  );

  // ===== WARNA KATEGORI ARTIKEL, EVENT & EDUKASI =====
  // Tema Event (Cokelat Hangat)
  static const Color eventDark = Color(0xFF8A541E);
  static const Color eventMain = Color(0xFFB07232);
  static const Color eventChip = Color(0xFF9C6024);
  static const Color eventBadgeBg = Color(0xFFFAEFDC);
  static const Color eventCardBg = Color(0xFFFDF9F3);
  static const Color eventBorder = Color(0xFFEBDEC8);

  // Tema Artikel (Teal / Biru Kehijauan)
  static const Color artikelDark = Color(0xFF1E5C6B);
  static const Color artikelMain = Color(0xFF2D7D8F);
  static const Color artikelChip = Color(0xFF236B7C);
  static const Color artikelBadgeBg = Color(0xFFE3F1F4);
  static const Color artikelCardBg = Color(0xFFF4F9FA);
  static const Color artikelBorder = Color(0xFFD2E4E8);

  // Tema Edukasi (Hijau Zamrud)
  static const Color edukasiDark = Color(0xFF157A4E);
  static const Color edukasiMain = Color(0xFF1E9E66);
  static const Color edukasiBadgeBg = Color(0xFFE6F4ED);
  static const Color edukasiCardBg = Color(0xFFF6FBF8);
  static const Color edukasiBorder = Color(0xFFD5E8DE);

  // Heading & Kode Hex CSS untuk Konten HTML Artikel
  static const Color artikelHeading = Color(0xFF182B24);
  static const String artikelHeadingHex = '#182B24';

  static const String eventBadgeHex = '#FAEFDC';
  static const String eventBorderHex = '#B07232';
  static const String eventDarkHex = '#8A541E';

  static const String artikelBadgeHex = '#E3F1F4';
  static const String artikelBorderHex = '#2D7D8F';
  static const String artikelDarkHex = '#1E5C6B';

  static const String edukasiBadgeHex = '#E6F4ED';
  static const String edukasiBorderHex = '#1E9E66';
  static const String edukasiDarkHex = '#157A4E';
}