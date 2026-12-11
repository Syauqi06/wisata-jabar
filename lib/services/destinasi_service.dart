import '../models/destinasi.dart';
import 'api_service.dart';

class DestinasiService {
  const DestinasiService(this._api);

  final ApiService _api;
  static const _resource = 'destinasi';

  Future<List<Destinasi>> getAll() async =>
      (await _api.getList(_resource))
          .map(Destinasi.fromJson)
          .toList(growable: false);

  Future<Destinasi> create(Destinasi destinasi) async =>
      Destinasi.fromJson(await _api.create(_resource, destinasi.toJson()));

  Future<Destinasi> update(Destinasi destinasi) async => Destinasi.fromJson(
    await _api.update(_resource, destinasi.id, destinasi.toJson()),
  );

  Future<void> delete(String id) => _api.delete(_resource, id);
}
