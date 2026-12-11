import 'package:flutter/material.dart';

import '../models/kategori.dart';
import 'category_form_screen.dart';

class AddCategoryScreen extends StatelessWidget {
  const AddCategoryScreen({required this.onSave, super.key});

  final Future<void> Function(Kategori category) onSave;

  @override
  Widget build(BuildContext context) => CategoryFormScreen(onSave: onSave);
}
