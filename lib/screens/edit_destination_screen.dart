import 'package:flutter/material.dart';

import '../models/destinasi.dart';
import '../models/kategori.dart';
import 'destination_form_screen.dart';

class EditDestinationScreen extends StatelessWidget {
  const EditDestinationScreen({
    required this.destination,
    required this.categories,
    required this.onSave,
    super.key,
  });

  final Destinasi destination;
  final List<Kategori> categories;
  final Future<void> Function(Destinasi destination) onSave;

  @override
  Widget build(BuildContext context) => DestinationFormScreen(
    categories: categories,
    destination: destination,
    onSave: onSave,
  );
}
