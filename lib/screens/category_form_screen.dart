import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/kategori.dart';

class CategoryFormScreen extends StatefulWidget {
  const CategoryFormScreen({required this.onSave, this.category, super.key});

  final Kategori? category;
  final Future<void> Function(Kategori category) onSave;

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.category?.namaKategori ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.category?.deskripsi ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final category = Kategori(
      id: widget.category?.id ?? '',
      namaKategori: _nameController.text.trim(),
      deskripsi: _descriptionController.text.trim(),
    );
    try {
      await widget.onSave(category);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan kategori: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.category == null ? 'Tambah kategori' : 'Edit kategori',
      ),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Kelompokkan destinasi alam agar lebih mudah ditemukan.',
            style: TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nameController,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Nama kategori wajib diisi'
                : null,
            decoration: const InputDecoration(
              labelText: 'Nama kategori',
              prefixIcon: Icon(Icons.category_outlined),
            ),
          ),
          const SizedBox(height: 13),
          TextFormField(
            controller: _descriptionController,
            maxLines: 4,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Deskripsi kategori wajib diisi'
                : null,
            decoration: const InputDecoration(
              labelText: 'Deskripsi kategori',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.subject_rounded),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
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
                  : widget.category == null
                  ? 'Simpan kategori'
                  : 'Simpan perubahan',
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
}
