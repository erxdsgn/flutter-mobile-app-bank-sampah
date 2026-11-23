import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_colors.dart';
import '../../models/artikel_model.dart';
import '../../services/api_service.dart';
import '../../widgets/primary_app_bar.dart';

class ArtikelCategoryPalette {
  final Color dark;
  final Color main;
  final Color badgeBg;
  final Color softCardBg;
  final Color softBorder;
  final String badgeHex;
  final String borderHex;
  final String darkHex;

  const ArtikelCategoryPalette({
    required this.dark,
    required this.main,
    required this.badgeBg,
    required this.softCardBg,
    required this.softBorder,
    required this.badgeHex,
    required this.borderHex,
    required this.darkHex,
  });

  static ArtikelCategoryPalette of(ItemDataModel data) {
    final String tema =
        (data.bannerTema ??
                (data.isEvent
                    ? 'event'
                    : (data.category == 'Artikel' ? 'artikel' : 'edukasi')))
            .toLowerCase();

    if (tema == 'event') {
      return const ArtikelCategoryPalette(
        dark: AppColors.eventDark,
        main: AppColors.eventMain,
        badgeBg: AppColors.eventBadgeBg,
        softCardBg: AppColors.eventCardBg,
        softBorder: AppColors.eventBorder,
        badgeHex: AppColors.eventBadgeHex,
        borderHex: AppColors.eventBorderHex,
        darkHex: AppColors.eventDarkHex,
      );
    }

    if (tema == 'artikel') {
      return const ArtikelCategoryPalette(
        dark: AppColors.artikelDark,
        main: AppColors.artikelMain,
        badgeBg: AppColors.artikelBadgeBg,
        softCardBg: AppColors.artikelCardBg,
        softBorder: AppColors.artikelBorder,
        badgeHex: AppColors.artikelBadgeHex,
        borderHex: AppColors.artikelBorderHex,
        darkHex: AppColors.artikelDarkHex,
      );
    }

    return const ArtikelCategoryPalette(
      dark: AppColors.edukasiDark,
      main: AppColors.edukasiMain,
      badgeBg: AppColors.edukasiBadgeBg,
      softCardBg: AppColors.edukasiCardBg,
      softBorder: AppColors.edukasiBorder,
      badgeHex: AppColors.edukasiBadgeHex,
      borderHex: AppColors.edukasiBorderHex,
      darkHex: AppColors.edukasiDarkHex,
    );
  }
}

class ArtikelBannerHeader extends StatelessWidget {
  final ItemDataModel data;
  final bool isDetailPage;

  const ArtikelBannerHeader({
    super.key,
    required this.data,
    required this.isDetailPage,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ArtikelCategoryPalette.of(data);
    final String tema =
        (data.bannerTema ??
                (data.isEvent
                    ? 'event'
                    : (data.category == 'Artikel' ? 'artikel' : 'edukasi')))
            .toLowerCase();

    String pillLabel = 'EDUKASI SAMPAH';
    IconData watermarkIcon = FluentIcons.leaf_two_24_regular;

    if (tema == 'event') {
      pillLabel = 'EVENT & AGENDA';
      watermarkIcon = FluentIcons.calendar_ltr_24_regular;
    } else if (tema == 'artikel') {
      pillLabel = 'ARTIKEL PILIHAN';
      watermarkIcon = FluentIcons.document_text_24_regular;
    }

    return ClipRRect(
      borderRadius: isDetailPage
          ? BorderRadius.zero
          : const BorderRadius.vertical(top: Radius.circular(17)),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: isDetailPage ? 136 : 108),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [palette.dark, palette.main],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Positioned(
              right: isDetailPage ? 20 : 14,
              top: 0,
              bottom: 0,
              child: Center(
                child: Icon(
                  watermarkIcon,
                  size: isDetailPage ? 64 : 50,
                  color: Colors.white.withOpacity(0.18),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                isDetailPage ? 22 : 18,
                isDetailPage ? 96 : 76,
                isDetailPage ? 22 : 18,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      pillLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    data.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isDetailPage ? 20 : 16.5,
                      fontWeight: FontWeight.w800,
                      height: 1.32,
                      letterSpacing: -0.2,
                    ),
                    maxLines: isDetailPage ? 4 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final ItemDataModel data;

  const DetailPage({super.key, required this.data});

  String _estimateReadTime(String htmlText) {
    final clean = htmlText
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (clean.isEmpty) return '1 menit baca';
    final words = clean.split(' ').where((w) => w.isNotEmpty).length;
    final minutes = (words / 180).ceil().clamp(1, 30);
    return '$minutes menit baca';
  }

  String _autoLinkHtml(String html) {
    // Kembalikan tag <a> yang ter-escape dari backend (&lt;a href="..."&gt;)
    final String normalized = html.replaceAllMapped(
      RegExp(
        r'&lt;a\s+href=(?:&quot;|")([^"&]+)(?:&quot;|")[^&]*&gt;(.*?)&lt;\/a&gt;',
        caseSensitive: false,
        dotAll: true,
      ),
      (m) => '<a href="${m.group(1)}">${m.group(2)}</a>',
    );

    // Ubah URL teks biasa (https://... atau www....) menjadi tag <a> agar bisa diklik
    final pattern = RegExp(
      r'(<a\b[^>]*>.*?<\/a>|<[^>]+>)|(https?:\/\/[^\s<>"\x27]+|www\.[^\s<>"\x27]+)',
      caseSensitive: false,
      dotAll: true,
    );

    return normalized.replaceAllMapped(pattern, (match) {
      if (match.group(1) != null) {
        return match.group(1)!;
      }

      String rawUrl = match.group(2)!;
      String trailing = '';
      while (rawUrl.isNotEmpty &&
          RegExp(r'[.,;:!?)\]]').hasMatch(rawUrl[rawUrl.length - 1])) {
        trailing = rawUrl[rawUrl.length - 1] + trailing;
        rawUrl = rawUrl.substring(0, rawUrl.length - 1);
      }

      final href = rawUrl.startsWith('http') ? rawUrl : 'https://$rawUrl';
      return '<a href="$href">$rawUrl</a>$trailing';
    });
  }

  Future<bool> _bukaLink(BuildContext context, String rawUrl) async {
    String target = rawUrl.replaceAll('&amp;', '&').trim();
    if (target.isEmpty || target == '#') return false;

    if (target.startsWith('/')) {
      target = ApiService.fixImageUrl(target);
    } else if (!target.contains('://') &&
        !target.startsWith('mailto:') &&
        !target.startsWith('tel:')) {
      target = 'https://$target';
    }

    final Uri? uri = Uri.tryParse(target);
    if (uri == null) return false;

    try {
      bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      // Fallback ke in-app browser / Chrome Custom Tabs jika externalApplication tertahan Android 11+
      if (!launched) {
        launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
      }

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Tidak dapat membuka tautan ini.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      return launched;
    } catch (_) {
      try {
        final fallback = await launchUrl(uri, mode: LaunchMode.platformDefault);
        if (fallback) return true;
      } catch (_) {}

      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Tautan tidak valid atau gagal dibuka.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ArtikelCategoryPalette.of(data);
    final bool hasImage =
        data.tipeTampilan == 'gambar' &&
        data.imageUrl != null &&
        data.imageUrl!.isNotEmpty;
    final bool isBanner = data.tipeTampilan == 'banner';
    final String readTime = _estimateReadTime(data.description);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PrimaryAppBar(
        title: data.isEvent ? 'Detail Event' : 'Baca Artikel',
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasImage)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: Container(
                        width: double.infinity,
                        color: palette.badgeBg,
                        child: Image.network(
                          ApiService.fixImageUrl(data.imageUrl!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                    ),
                  ),
                )
              else if (isBanner)
                ArtikelBannerHeader(data: data, isDetailPage: true),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isBanner) ...[
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: palette.badgeBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              data.category,
                              style: TextStyle(
                                color: palette.dark,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            FluentIcons.clock_24_regular,
                            size: 14,
                            color: AppColors.hint,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            readTime,
                            style: const TextStyle(
                              color: AppColors.subtitle,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        data.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.32,
                          letterSpacing: -0.3,
                          color: AppColors.text,
                        ),
                      ),
                      if (data.extraInfo != null &&
                          data.extraInfo!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              FluentIcons.calendar_ltr_24_regular,
                              size: 15,
                              color: palette.dark,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                data.extraInfo!,
                                style: const TextStyle(
                                  color: AppColors.subtitle,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ] else ...[
                      Row(
                        children: [
                          if (data.extraInfo != null &&
                              data.extraInfo!.isNotEmpty) ...[
                            Icon(
                              FluentIcons.calendar_ltr_24_regular,
                              size: 15,
                              color: palette.dark,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                data.extraInfo!,
                                style: const TextStyle(
                                  color: AppColors.subtitle,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Icon(
                            FluentIcons.clock_24_regular,
                            size: 15,
                            color: palette.dark,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            readTime,
                            style: const TextStyle(
                              color: AppColors.subtitle,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: Divider(height: 1, color: AppColors.divider),
                    ),

                    HtmlWidget(
                      _autoLinkHtml(data.description),
                      onTapUrl: (url) => _bukaLink(context, url),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        color: AppColors.text,
                        height: 1.78,
                      ),
                      customStylesBuilder: (element) {
                        if (element.localName == 'a') {
                          return {
                            'color': palette.darkHex,
                            'font-weight': '700',
                            'text-decoration': 'underline',
                          };
                        }
                        if (element.localName == 'p') {
                          return {'margin-top': '0', 'margin-bottom': '14px'};
                        }
                        if (element.localName == 'blockquote') {
                          return {
                            'border-left': '3.5px solid ${palette.borderHex}',
                            'margin': '14px 0',
                            'padding': '10px 14px',
                            'background-color': palette.badgeHex,
                            'color': palette.darkHex,
                            'border-radius': '0 10px 10px 0',
                          };
                        }
                        if (element.localName == 'h2' ||
                            element.localName == 'h3' ||
                            element.localName == 'h4') {
                          return {
                            'color': '#182B24',
                            'margin-top': '20px',
                            'margin-bottom': '8px',
                            'line-height': '1.35',
                          };
                        }
                        if (element.localName == 'ul' ||
                            element.localName == 'ol') {
                          return {
                            'margin-top': '6px',
                            'margin-bottom': '14px',
                            'padding-left': '20px',
                          };
                        }
                        if (element.localName == 'li') {
                          return {'margin-bottom': '6px'};
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
