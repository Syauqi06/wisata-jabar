import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/kategori.dart';

class CategoryItem extends StatelessWidget {
  const CategoryItem({required this.category, required this.onTap, super.key});

  final Kategori category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 82,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppTheme.greenLight,
              borderRadius: BorderRadius.circular(19),
            ),
            child: Icon(
              _iconFor(category.namaKategori),
              color: AppTheme.green,
              size: 26,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            category.namaKategori,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: AppTheme.ink),
          ),
        ],
      ),
    ),
  );
}

IconData categoryIcon(String name) => _iconFor(name);

IconData _iconFor(String name) {
  final normalized = name.toLowerCase();
  if (normalized.contains('gunung')) return Icons.terrain_rounded;
  if (normalized.contains('curug') || normalized.contains('air terjun')) {
    return Icons.waterfall_chart_rounded;
  }
  if (normalized.contains('pantai')) return Icons.beach_access_rounded;
  if (normalized.contains('danau')) return Icons.waves_rounded;
  return Icons.forest_rounded;
}
