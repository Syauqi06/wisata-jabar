import '../models/destinasi.dart';
import '../models/kategori.dart';
import 'api_service.dart';
import 'destinasi_service.dart';

class KategoriService {
  const KategoriService(this._api, this._destinasiService);

  final ApiService _api;
  final DestinasiService _destinasiService;
  static const _resource = 'kategori';

  Future<List<Kategori>> getAll() async =>
      (await _api.getList(_resource))
          .map(Kategori.fromJson)
          .toList(growable: false);

  Future<Kategori> create(Kategori kategori) async =>
      Kategori.fromJson(await _api.create(_resource, kategori.toJson()));

  Future<Kategori> update(Kategori kategori) async => Kategori.fromJson(
    await _api.update(_resource, kategori.id, kategori.toJson()),
  );

  Future<void> delete(String id) async {
    final List<Destinasi> destinations = await _destinasiService.getAll();
    if (destinations.any((destination) => destination.kategoriId == id)) {
      throw StateError(
        'Kategori ini masih digunakan oleh destinasi. Pindahkan destinasi ke kategori lain sebelum menghapusnya.',
      );
    }
    await _api.delete(_resource, id);
  }
}
