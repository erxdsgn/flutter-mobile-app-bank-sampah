import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart'; 
import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../models/item_setoran_model.dart';

class WasteItemTile extends StatelessWidget {
  final ItemSetoranModel item;
  final VoidCallback onDelete;

  const WasteItemTile({
    super.key,
    required this.item,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final kategori = item.kategori;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surfaceTint, // Background sama dengan icon kamera
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.2), 
                width: 1,
              ),
            ),
            child: const Icon(
              FluentIcons.recycle_20_filled, 
              size: 24,
              color: AppColors.primaryDark, 
            ),
          ),
          const SizedBox(width: 12),
          
          // ===== TEKS KATEGORI & HARGA =====
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kategori.namaKategori,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${Formatters.rupiah(kategori.hargaSatuan)} / ${kategori.satuan}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.subtitle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          
          // ===== JUMLAH & SUBTOTAL =====
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Jumlah : ${Formatters.jumlah(item.jumlah, kategori.satuan)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.subtitle,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Subtotal : ${Formatters.rupiah(item.subtotal)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          
          IconButton(
            tooltip: 'Hapus',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            icon: const Icon(
              FluentIcons.delete_24_regular, 
              size: 22,
              color: AppColors.danger,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}