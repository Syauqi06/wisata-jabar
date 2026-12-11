import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/destinasi.dart';
import '../models/kategori.dart';
import '../widgets/destination_card.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    required this.destinations,
    required this.categories,
    required this.categoryName,
    required this.initialQuery,
    required this.initialCategoryId,
    required this.onDestinationTap,
    super.key,
  });

  final List<Destinasi> destinations;
  final List<Kategori> categories;
  final String Function(String id) categoryName;
  final String initialQuery;
  final String initialCategoryId;
  final ValueChanged<Destinasi> onDestinationTap;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final TextEditingController _searchController;
  String _selectedCategoryId = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _selectedCategoryId = widget.initialCategoryId;
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery != widget.initialQuery &&
        widget.initialQuery != _searchController.text) {
      _searchController.text = widget.initialQuery;
    }
    if (oldWidget.initialCategoryId != widget.initialCategoryId) {
      _selectedCategoryId = widget.initialCategoryId;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.destinations.where((destination) {
      final matchesQuery =
          query.isEmpty ||
          destination.nama.toLowerCase().contains(query) ||
          destination.lokasi.toLowerCase().contains(query);
      final matchesCategory =
          _selectedCategoryId.isEmpty ||
          destination.kategoriId == _selectedCategoryId;
      return matchesQuery && matchesCategory;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 5),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari nama atau lokasi...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
        ),
        if (widget.categories.isNotEmpty)
          SizedBox(
            height: 55,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
              scrollDirection: Axis.horizontal,
              children: [
                _FilterChip(
                  label: 'Semua',
                  selected: _selectedCategoryId.isEmpty,
                  onTap: () => setState(() => _selectedCategoryId = ''),
                ),
                ...widget.categories.map(
                  (category) => _FilterChip(
                    label: category.namaKategori,
                    selected: _selectedCategoryId == category.id,
                    onTap: () =>
                        setState(() => _selectedCategoryId = category.id),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.travel_explore_rounded,
                          size: 48,
                          color: AppTheme.green,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.destinations.isEmpty
                              ? 'Belum ada destinasi dari MockAPI.'
                              : 'Destinasi tidak ditemukan.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 13),
                  itemBuilder: (context, index) {
                    final destination = filtered[index];
                    return DestinationCard(
                      destination: destination,
                      categoryName: widget.categoryName(destination.kategoriId),
                      onTap: () => widget.onDestinationTap(destination),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.greenLight,
      labelStyle: TextStyle(
        color: selected ? AppTheme.green : AppTheme.muted,
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      side: BorderSide(
        color: selected ? AppTheme.greenLight : const Color(0xFFE6EAE6),
      ),
    ),
  );
}
