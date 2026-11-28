import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/helpers/transaction_helpers.dart';
import '../../models/product_model.dart';
import '../../services/api_service.dart';
import '../../services/product_service.dart';
import '../../widgets/primary_app_bar.dart';
import '../../widgets/product_card.dart';
import '../../widgets/search_input.dart';
import '../../widgets/skeleton_box.dart';
import 'product_detail_page.dart';

String formatHargaProduk(ProductModel product) {
  final raw = product.hargaFormatted.trim();
  if (raw.isNotEmpty) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.\-]'), '');
    final parsed = double.tryParse(cleaned);
    if (parsed != null) {
      return formatRupiah(parsed);
    }
    return raw;
  }
  return formatRupiah(0);
}

class ProductPage extends StatefulWidget {
  final String tokenWarga;
  final VoidCallback? onBackToHome;

  const ProductPage({super.key, required this.tokenWarga, this.onBackToHome});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  static const String _adminPhone = "6282141055879";

  final ProductService _productService = ProductService();
  late Future<List<ProductModel>> _futureProducts;
  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _futureProducts = _load();
  }

  Future<List<ProductModel>> _load() =>
      _productService.getKatalogProduk(widget.tokenWarga);

  Future<void> _refresh() async {
    final future = _load();
    setState(() => _futureProducts = future);
    await future.catchError((_) => <ProductModel>[]);
  }

  void _handleBackToHome() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _launchWhatsApp(ProductModel product) async {
    await ProductDetailPage.openWhatsAppOrder(
      context,
      product,
      fallbackPhone: _adminPhone,
    );
  }

  void _showDetail(ProductModel product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: ProductDetailPage(
          product: product,
          onPesan: () => _launchWhatsApp(product),
        ),
      ),
    );
  }

  Widget _pesan(String teks, {Color color = AppColors.muted}) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        teks,
        textAlign: TextAlign.center,
        style: TextStyle(color: color, fontSize: 14),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final shouldInterceptBack =
        widget.onBackToHome != null || Navigator.of(context).canPop();

    return PopScope(
      canPop: !shouldInterceptBack,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && shouldInterceptBack) {
          _handleBackToHome();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceGrey,
        appBar: const PrimaryAppBar(
          title: "Produk Daur Ulang",
          automaticallyImplyLeading: false,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SearchInput(
                hintText: "Cari produk daur ulang...",
                onChanged: (value) =>
                    setState(() => _keyword = value.toLowerCase().trim()),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<ProductModel>>(
                future: _futureProducts,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const _ProductGridSkeleton();
                  }
                  if (snapshot.hasError) {
                    return _pesan(
                      "Gagal memuat produk:\n${snapshot.error}",
                      color: AppColors.danger,
                    );
                  }

                  final semua = snapshot.data ?? [];
                  if (semua.isEmpty) {
                    return _pesan("Belum ada produk daur ulang tersedia.");
                  }

                  final productList = semua
                      .where(
                        (p) => p.namaProduk.toLowerCase().contains(_keyword),
                      )
                      .toList();
                  if (productList.isEmpty) {
                    return _pesan("Produk tidak ditemukan.");
                  }

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _refresh,
                    child: GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.72,
                          ),
                      itemCount: productList.length,
                      itemBuilder: (context, index) {
                        final product = productList[index];

                        return ProductCard(
                          name: product.namaProduk,
                          price: formatHargaProduk(product),
                          imagePath: ApiService.fixImageUrl(product.fotoUrl),
                          onTap: () => _showDetail(product),
                          onTapWhatsApp: () => _launchWhatsApp(product),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductGridSkeleton extends StatelessWidget {
  const _ProductGridSkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.72,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SkeletonBox(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 12,
                ),
              ),
              SizedBox(height: 10),
              SkeletonBox(width: 100, height: 12),
              SizedBox(height: 6),
              SkeletonBox(width: 60, height: 10),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SkeletonBox(width: 65, height: 14),
                  SkeletonBox(width: 32, height: 32, borderRadius: 16),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}