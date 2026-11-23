import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/app_colors.dart';
import '../../widgets/primary_app_bar.dart';

class WebViewArtikelPage extends StatefulWidget {
  final String title;
  final String url;

  const WebViewArtikelPage({
    super.key,
    required this.title,
    required this.url,
  });

  @override
  State<WebViewArtikelPage> createState() => _WebViewArtikelPageState();
}

class _WebViewArtikelPageState extends State<WebViewArtikelPage> {
  late final WebViewController _controller;
  int _progress = 0;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    final String trimmed = widget.url.trim();
    final String normalizedUrl =
        (trimmed.startsWith('http://') || trimmed.startsWith('https://'))
            ? trimmed
            : 'https://$trimmed';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
          onPageStarted: (_) {
            if (mounted) setState(() => _hasError = false);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? true) {
              if (mounted) setState(() => _hasError = true);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(normalizedUrl));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _controller.canGoBack()) {
          await _controller.goBack();
        } else if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: PrimaryAppBar(
          title: widget.title,
          actions: [
            IconButton(
              icon: const Icon(
                FluentIcons.arrow_sync_24_regular,
                color: Colors.white,
              ),
              onPressed: () => _controller.reload(),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              if (_progress < 100 && !_hasError)
                LinearProgressIndicator(
                  value: _progress / 100,
                  minHeight: 3,
                  backgroundColor: AppColors.primarySoft,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              Expanded(
                child: _hasError
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                FluentIcons.wifi_off_24_regular,
                                size: 42,
                                color: AppColors.hint,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Gagal memuat halaman artikel.\nPeriksa koneksi internet Anda.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.subtitle,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => _controller.reload(),
                                child: const Text('Muat Ulang'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : WebViewWidget(controller: _controller),
              ),
            ],
          ),
        ),
      ),
    );
  }
}