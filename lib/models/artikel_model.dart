class ItemDataModel {
  final int idArtikel;
  final String title;
  final String description;
  final String category;
  final bool isEvent;
  final String? extraInfo;
  final String? imageUrl;
  final String tipeTampilan; // 'gambar' | 'banner' | 'teks'
  final String? bannerTema;  // 'edukasi' | 'event' | 'artikel' | null
  final String? linkUrl;

  ItemDataModel({
    required this.idArtikel,
    required this.title,
    required this.description,
    required this.category,
    required this.isEvent,
    this.extraInfo,
    this.imageUrl,
    this.tipeTampilan = 'teks',
    this.bannerTema,
    this.linkUrl,
  });

  bool get isExternalLink => linkUrl != null && linkUrl!.isNotEmpty;

  factory ItemDataModel.fromJson(Map<String, dynamic> json) {
    String jenis = (json['jenis'] ?? 'artikel').toString().toLowerCase();
    bool isEv = jenis == 'acara' || jenis == 'event';

    String kategoriLabel = 'Artikel';
    if (jenis == 'edukasi') {
      kategoriLabel = 'Edukasi';
    } else if (isEv) {
      kategoriLabel = 'Event';
    }

    String? rawGambar = json['gambar']?.toString();
    String tipe = (json['tipe_tampilan'] ?? '').toString().toLowerCase();
    String? tema = json['banner_tema']?.toString().toLowerCase();

    if (tipe.isEmpty) {
      if (rawGambar != null && rawGambar.startsWith('banner:')) {
        tipe = 'banner';
        tema = rawGambar.replaceFirst('banner:', '');
      } else if (rawGambar != null && rawGambar.isNotEmpty) {
        tipe = 'gambar';
      } else {
        tipe = 'teks';
      }
    }

    String rawTitle = (json['judul'] ?? '').toString().trim();
    String formattedTitle = _formatTitleIfLowercase(rawTitle);
    String kontenRaw = (json['konten'] ?? '').toString();

    String? resolvedLink = (json['link_url'] ?? '').toString().trim();
    if (resolvedLink.isEmpty || resolvedLink == 'null') {
      resolvedLink = _extractSingleUrl(kontenRaw);
    } else {
      resolvedLink = resolvedLink.replaceAll('&amp;', '&');
      if (!resolvedLink.startsWith('http')) {
        resolvedLink = 'https://$resolvedLink';
      }
    }

    return ItemDataModel(
      idArtikel: json['id_artikel'] is int
          ? json['id_artikel']
          : int.tryParse(json['id_artikel'].toString()) ?? 0,
      title: formattedTitle,
      description: kontenRaw,
      category: kategoriLabel,
      isEvent: isEv,
      extraInfo: json['tanggal_publish'] != null
          ? 'Dipublikasikan: ${json['tanggal_publish'].toString().split('T')[0]}'
          : 'Draft',
      imageUrl: tipe == 'gambar' ? rawGambar : null,
      tipeTampilan: tipe,
      bannerTema: tema,
      linkUrl: resolvedLink,
    );
  }

  static String? _extractSingleUrl(String rawHtml) {
    final clean = rawHtml
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .trim();
    final isUrl = RegExp(
      r'^(https?:\/\/|www\.)[^\s]+$',
      caseSensitive: false,
    ).hasMatch(clean);
    if (!isUrl) return null;
    return clean.startsWith('http') ? clean : 'https://$clean';
  }

  static String _formatTitleIfLowercase(String text) {
    if (text.isEmpty) return text;
    if (text == text.toLowerCase()) {
      return text
          .split(' ')
          .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
    }
    return text;
  }
}