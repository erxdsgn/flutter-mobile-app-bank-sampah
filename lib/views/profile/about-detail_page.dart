import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import '../../../../core/app_colors.dart';
import '../../../../widgets/primary_app_bar.dart';
import '../../models/about_model.dart';

class FaqDetailPage extends StatelessWidget {
  final FaqItem faqItem;

  const FaqDetailPage({super.key, required this.faqItem});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const PrimaryAppBar(title: "FAQ"),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // breadcrumb
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text("FAQ", style: TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(width: 4),
                const Icon(
                  FluentIcons.chevron_right_16_regular,
                  size: 14,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 4),
                const Text("Tentang Kami", style: TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(width: 4),
                const Icon(
                  FluentIcons.chevron_right_16_regular,
                  size: 14,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    faqItem.question,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // konten
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    faqItem.question,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: Color(0xFFEEEEEE)),
                  const SizedBox(height: 16),

                  Text(
                    faqItem.answer,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textDark,
                      height: 1.6,
                    ),
                  ),

                  if (faqItem.relatedArticle != null) ...[
                    const SizedBox(height: 32),
                    const Divider(color: Color(0xFFEEEEEE)),
                    const SizedBox(height: 16),
                    const Text(
                      "Artikel Terkait",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () {},
                      child: Text(
                        faqItem.relatedArticle!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}