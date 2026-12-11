import 'package:flutter/material.dart';

import '../models/destinasi.dart';
import '../models/kategori.dart';
import 'destination_form_screen.dart';

class AddDestinationScreen extends StatelessWidget {
  const AddDestinationScreen({
    required this.categories,
    required this.onSave,
    super.key,
  });

  final List<Kategori> categories;
  final Future<void> Function(Destinasi destination) onSave;

  @override
  Widget build(BuildContext context) => DestinationFormScreen(
    categories: categories,
    onSave: (destination) => onSave(destination),
  );
}
