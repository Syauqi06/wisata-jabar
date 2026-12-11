import 'package:flutter/material.dart';

import '../models/kategori.dart';
import 'category_form_screen.dart';

class EditCategoryScreen extends StatelessWidget {
  const EditCategoryScreen({
    required this.category,
    required this.onSave,
    super.key,
  });

  final Kategori category;
  final Future<void> Function(Kategori category) onSave;

  @override
  Widget build(BuildContext context) =>
      CategoryFormScreen(category: category, onSave: onSave);
}
