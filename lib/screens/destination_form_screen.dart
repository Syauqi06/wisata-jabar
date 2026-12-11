import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/destinasi.dart';
import '../models/kategori.dart';

class DestinationFormScreen extends StatefulWidget {
  const DestinationFormScreen({
    required this.categories,
    required this.onSave,
    this.destination,
    super.key,
  });

  final List<Kategori> categories;
  final Destinasi? destination;
  final Future<void> Function(Destinasi destination) onSave;

  @override
  State<DestinationFormScreen> createState() => _DestinationFormScreenState();
}

class _DestinationFormScreenState extends State<DestinationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _imageController;
  late final TextEditingController _priceController;
  String? _categoryId;
  bool _saving = false;

  bool get _isEditing => widget.destination != null;

  @override
  void initState() {
    super.initState();
    final destination = widget.destination;
    _nameController = TextEditingController(text: destination?.nama ?? '');
    _locationController = TextEditingController(
      text: destination?.lokasi ?? '',
    );
    _descriptionController = TextEditingController(
      text: destination?.deskripsi ?? '',
    );
    _imageController = TextEditingController(text: destination?.gambar ?? '');
    _priceController = TextEditingController(
      text: destination == null ? '' : destination.hargaTiket.toString(),
    );
    _categoryId = widget.categories.any((c) => c.id == destination?.kategoriId)
        ? destination?.kategoriId
        : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _imageController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final old = widget.destination;
    final destination = Destinasi(
      id: old?.id ?? '',
      nama: _nameController.text.trim(),
      lokasi: _locationController.text.trim(),
      deskripsi: _descriptionController.text.trim(),
      gambar: _imageController.text.trim(),
      hargaTiket: num.parse(_priceController.text.trim()),
      kategoriId: _categoryId!,
    );
    try {
      await widget.onSave(destination);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan destinasi: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_isEditing ? 'Edit destinasi' : 'Tambah destinasi'),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        children: [
          const Text(
            'Ceritakan tempat alam favoritmu di Jawa Barat.',
            style: TextStyle(color: AppTheme.muted, fontSize: 14),
          ),
          const SizedBox(height: 20),
          _field(
            _nameController,
            'Nama destinasi',
            icon: Icons.landscape_outlined,
          ),
          const SizedBox(height: 13),
          _field(
            _locationController,
            'Kabupaten / kota',
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 13),
          _field(
            _descriptionController,
            'Deskripsi',
            icon: Icons.subject_rounded,
            maxLines: 4,
          ),
          const SizedBox(height: 13),
          _field(
            _imageController,
            'URL gambar (https://...)',
            icon: Icons.image_outlined,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'URL gambar wajib diisi';
              }
              final uri = Uri.tryParse(value.trim());
              if (uri == null ||
                  !uri.hasScheme ||
                  (uri.scheme != 'http' && uri.scheme != 'https') ||
                  uri.host.isEmpty) {
                return 'Masukkan URL gambar http atau https yang valid';
              }
              return null;
            },
          ),
          const SizedBox(height: 13),
          _field(
            _priceController,
            'Harga tiket masuk (Rp)',
            icon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
            validator: (value) {
              final price = num.tryParse(value?.trim() ?? '');
              if (price == null || price < 0) {
                return 'Masukkan harga berupa angka nol atau lebih';
              }
              return null;
            },
          ),
          const SizedBox(height: 13),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: const InputDecoration(
              labelText: 'Kategori wisata',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: widget.categories
                .map(
                  (category) => DropdownMenuItem(
                    value: category.id,
                    child: Text(category.namaKategori),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _categoryId = value),
            validator: (value) =>
                value == null ? 'Pilih kategori terlebih dahulu' : null,
          ),
          if (widget.categories.isEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Tambahkan kategori terlebih dahulu sebelum menyimpan destinasi.',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saving || widget.categories.isEmpty ? null : _submit,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(
              _saving
                  ? 'Menyimpan...'
                  : _isEditing
                  ? 'Simpan perubahan'
                  : 'Simpan destinasi',
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: AppTheme.green,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    maxLines: maxLines,
    keyboardType: keyboardType,
    validator:
        validator ??
        (value) =>
            value == null || value.trim().isEmpty ? '$label wajib diisi' : null,
    decoration: InputDecoration(
      labelText: label,
      alignLabelWithHint: maxLines > 1,
      prefixIcon: Icon(icon),
    ),
  );
}
