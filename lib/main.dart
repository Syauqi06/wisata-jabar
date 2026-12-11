import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'models/destinasi.dart';
import 'models/kategori.dart';
import 'screens/add_category_screen.dart';
import 'screens/add_destination_screen.dart';
import 'screens/category_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/edit_category_screen.dart';
import 'screens/edit_destination_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'services/api_service.dart';
import 'services/destinasi_service.dart';
import 'services/kategori_service.dart';
import 'widgets/bottom_navbar.dart';

void main() {
  runApp(const JelajahJabarApp());
}

class JelajahJabarApp extends StatelessWidget {
  const JelajahJabarApp({this.apiService, super.key});

  final ApiService? apiService;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Jelajah Jabar',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: MainShell(apiService: apiService),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({this.apiService, super.key});

  final ApiService? apiService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final ApiService _api;
  late final DestinasiService _destinationService;
  late final KategoriService _categoryService;

  List<Destinasi> _destinations = const [];
  List<Kategori> _categories = const [];
  int _tabIndex = 0;
  bool _loading = false;
  String? _loadError;
  String _exploreQuery = '';
  String _exploreCategoryId = '';

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ApiService();
    _destinationService = DestinasiService(_api);
    _categoryService = KategoriService(_api, _destinationService);
    if (_api.isConfigured) _loadData();
  }

  Future<void> _loadData() async {
    if (!_api.isConfigured) return;
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final destinationFuture = _destinationService.getAll();
      final categoryFuture = _categoryService.getAll();
      final destinations = await destinationFuture;
      final categories = await categoryFuture;
      if (!mounted) return;
      setState(() {
        _destinations = destinations;
        _categories = categories;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  String _categoryName(String id) {
    for (final category in _categories) {
      if (category.id == id) return category.namaKategori;
    }
    return '';
  }

  int _destinationCount(String categoryId) => _destinations
      .where((destination) => destination.kategoriId == categoryId)
      .length;

  void _search(String query) {
    setState(() {
      _exploreQuery = query;
      _exploreCategoryId = '';
      _tabIndex = 1;
    });
  }

  void _selectCategory(String id) {
    setState(() {
      _exploreQuery = '';
      _exploreCategoryId = id;
      _tabIndex = 1;
    });
  }

  Future<void> _openAddDestination() async {
    if (!_api.isConfigured) {
      _showMessage('Atur URL MockAPI terlebih dahulu untuk menambah data.');
      return;
    }
    if (_categories.isEmpty) {
      _showMessage('Tambahkan kategori terlebih dahulu melalui menu Kategori.');
      return;
    }
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddDestinationScreen(
          categories: _categories,
          onSave: _destinationService.create,
        ),
      ),
    );
    if (saved == true) await _loadData();
  }

  Future<bool> _editDestination(Destinasi destination) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditDestinationScreen(
          destination: destination,
          categories: _categories,
          onSave: _destinationService.update,
        ),
      ),
    );
    if (saved == true) await _loadData();
    return saved == true;
  }

  Future<void> _openDetail(Destinasi destination) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          destination: destination,
          categoryName: _categoryName(destination.kategoriId),
          onEdit: _editDestination,
          onDelete: _destinationService.delete,
        ),
      ),
    );
    if (changed == true) await _loadData();
  }

  Future<void> _openAddCategory() async {
    if (!_api.isConfigured) {
      _showMessage('Atur URL MockAPI terlebih dahulu untuk menambah data.');
      return;
    }
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddCategoryScreen(onSave: _categoryService.create),
      ),
    );
    if (saved == true) await _loadData();
  }

  Future<void> _editCategory(Kategori category) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditCategoryScreen(
          category: category,
          onSave: _categoryService.update,
        ),
      ),
    );
    if (saved == true) await _loadData();
  }

  Future<void> _deleteCategory(String id) async {
    await _categoryService.delete(id);
    await _loadData();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String get _title => switch (_tabIndex) {
    0 => 'Jelajah Jabar',
    1 => 'Eksplorasi',
    _ => 'Kategori wisata',
  };

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        destinations: _destinations,
        categories: _categories,
        categoryName: _categoryName,
        onDestinationTap: _openDetail,
        onSearch: _search,
        onCategoryTap: _selectCategory,
      ),
      ExploreScreen(
        destinations: _destinations,
        categories: _categories,
        categoryName: _categoryName,
        initialQuery: _exploreQuery,
        initialCategoryId: _exploreCategoryId,
        onDestinationTap: _openDetail,
      ),
      CategoryScreen(
        categories: _categories,
        destinationCount: _destinationCount,
        onAdd: _openAddCategory,
        onEdit: _editCategory,
        onDelete: _deleteCategory,
      ),
    ];

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: AppBar(
              title: Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis),
              actions: [
                IconButton(
                  tooltip: 'Muat ulang',
                  onPressed: _api.isConfigured && !_loading ? _loadData : null,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: SizedBox.expand(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border.symmetric(
                  vertical: BorderSide(color: Color(0xFFE9EDE9)),
                ),
              ),
              child: Column(
                children: [
                  if (!_api.isConfigured) const _ApiSetupNotice(),
                  if (_loadError != null)
                    _ApiErrorNotice(error: _loadError!, onRetry: _loadData),
                  if (_loading)
                    const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(color: AppTheme.green),
                      ),
                    )
                  else
                    Expanded(
                      child: IndexedStack(index: _tabIndex, children: pages),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: _tabIndex == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAddDestination,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah wisata'),
            ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: BottomNavbar(
            currentIndex: _tabIndex,
            onTap: (index) => setState(() => _tabIndex = index),
          ),
        ),
      ),
    );
  }
}

class _ApiSetupNotice extends StatelessWidget {
  const _ApiSetupNotice();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(16, 5, 16, 5),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3D9),
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hubungkan MockAPI',
          style: TextStyle(color: AppTheme.ink, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 4),
        Text(
          'Jalankan dengan --dart-define=MOCKAPI_BASE_URL=https://<project-id>.mockapi.io/api/v1',
          style: TextStyle(color: AppTheme.muted, fontSize: 11),
        ),
      ],
    ),
  );
}

class _ApiErrorNotice extends StatelessWidget {
  const _ApiErrorNotice({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(16, 5, 16, 5),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0xFFFFE9E7),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(Icons.cloud_off_outlined, color: Colors.red),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Tidak dapat memuat MockAPI: $error',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppTheme.ink),
          ),
        ),
        IconButton(
          tooltip: 'Coba lagi',
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
  );
}
