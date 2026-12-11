import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/destinasi.dart';
import '../models/kategori.dart';
import '../widgets/category_item.dart';
import '../widgets/destination_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.destinations,
    required this.categories,
    required this.categoryName,
    required this.onDestinationTap,
    required this.onSearch,
    required this.onCategoryTap,
    super.key,
  });

  final List<Destinasi> destinations;
  final List<Kategori> categories;
  final String Function(String id) categoryName;
  final ValueChanged<Destinasi> onDestinationTap;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final recommended = destinations.take(5).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 9, 20, 24),
      children: [
        const Text(
          'Wilujeng sumping,',
          style: TextStyle(color: AppTheme.muted, fontSize: 14),
        ),
        const SizedBox(height: 3),
        const Text(
          'Jelajahi keindahan Jabar',
          style: TextStyle(
            color: AppTheme.ink,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          textInputAction: TextInputAction.search,
          onSubmitted: onSearch,
          decoration: const InputDecoration(
            hintText: 'Cari destinasi wisata...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 24),
        _SectionTitle(
          title: 'Kategori wisata',
          action: 'Lihat semua',
          onTap: () => onCategoryTap(''),
        ),
        const SizedBox(height: 13),
        if (categories.isEmpty)
          const _EmptyHint(
            text: 'API sudah terhubung, tetapi belum ada kategori. Buka menu Kategori untuk menambahkannya.',
          )
        else
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) => CategoryItem(
                category: categories[index],
                onTap: () => onCategoryTap(categories[index].id),
              ),
            ),
          ),
        const SizedBox(height: 22),
        _SectionTitle(
          title: 'Rekomendasi alam',
          action: 'Jelajahi',
          onTap: () => onSearch(''),
        ),
        const SizedBox(height: 13),
        if (recommended.isEmpty)
          const _EmptyHint(
            text: 'Belum ada destinasi. Tambahkan kategori terlebih dahulu, lalu tekan tombol Tambah wisata.',
          )
        else
          ...recommended.map(
            (destination) => Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: DestinationCard(
                destination: destination,
                categoryName: categoryName(destination.kategoriId),
                onTap: () => onDestinationTap(destination),
              ),
            ),
          ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({required this.title, this.action, this.onTap, super.key});

  final String title;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      _SectionTitle(title: title, action: action, onTap: onTap);
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.action, this.onTap});

  final String title;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            color: AppTheme.ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      if (action != null)
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            foregroundColor: AppTheme.green,
          ),
          child: Text(action!),
        ),
    ],
  );
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      text,
      style: const TextStyle(color: AppTheme.muted, fontSize: 13),
    ),
  );
}
