import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_application_1/models/destinasi.dart';
import 'package:flutter_application_1/models/kategori.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/destinasi_service.dart';
import 'package:flutter_application_1/services/kategori_service.dart';

void main() {
  test('uses the supplied Jelajah Jabar API URL by default', () {
    final api = ApiService(
      client: MockClient((_) async => http.Response('', 200)),
    );

    expect(
      api.endpoint('destinasi').toString(),
      'https://6b1ba96911ecea21e8b754fb.mockapi.io/api/v1/destinasi',
    );
  });

  test('destinasi CRUD uses MockAPI resource and HTTP verbs', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.method == 'GET') {
        return http.Response(
          jsonEncode([_destinationJson()]),
          200,
          request: request,
        );
      }
      if (request.method == 'DELETE') {
        return http.Response('', 200, request: request);
      }
      return http.Response(
        jsonEncode({
          ...jsonDecode(request.body) as Map<String, dynamic>,
          'id': 'd1',
        }),
        200,
        request: request,
      );
    });
    final api = ApiService(
      client: client,
      baseUrl: 'https://project.mockapi.io/api/v1/',
    );
    final service = DestinasiService(api);
    final destination = Destinasi.fromJson(_destinationJson());

    expect((await service.getAll()).single.nama, 'Kawah Putih');
    await service.create(destination);
    await service.update(destination);
    await service.delete(destination.id);

    expect(requests.map((request) => '${request.method} ${request.url.path}'), [
      'GET /api/v1/destinasi',
      'POST /api/v1/destinasi',
      'PUT /api/v1/destinasi/d1',
      'DELETE /api/v1/destinasi/d1',
    ]);
    expect(jsonDecode(requests[1].body)['kategoriId'], 'k1');
  });

  test(
    'category delete is blocked while a destination references it',
    () async {
      final requests = <http.Request>[];
      final api = ApiService(
        baseUrl: 'https://project.mockapi.io/api/v1',
        client: MockClient((request) async {
          requests.add(request);
          return http.Response(
            jsonEncode([_destinationJson()]),
            200,
            request: request,
          );
        }),
      );
      final destinations = DestinasiService(api);
      final categories = KategoriService(api, destinations);

      await expectLater(categories.delete('k1'), throwsA(isA<StateError>()));

      expect(requests, hasLength(1));
      expect(requests.single.url.path, '/api/v1/destinasi');
    },
  );

  test('category CRUD is sent to the kategori resource', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.method == 'GET') {
        return http.Response('[]', 200, request: request);
      }
      if (request.method == 'DELETE') {
        return http.Response('', 200, request: request);
      }
      return http.Response(
        jsonEncode({
          ...jsonDecode(request.body) as Map<String, dynamic>,
          'id': 'k1',
        }),
        200,
        request: request,
      );
    });
    final api = ApiService(
      client: client,
      baseUrl: 'https://project.mockapi.io/api/v1',
    );
    final service = KategoriService(api, DestinasiService(api));
    const category = Kategori(
      id: 'k1',
      namaKategori: 'Gunung',
      deskripsi: 'Pegunungan',
    );

    expect((await service.getAll()), isEmpty);
    await service.create(category);
    await service.update(category);
    await service.delete(category.id);

    expect(requests.map((request) => '${request.method} ${request.url.path}'), [
      'GET /api/v1/kategori',
      'POST /api/v1/kategori',
      'PUT /api/v1/kategori/k1',
      'GET /api/v1/destinasi',
      'DELETE /api/v1/kategori/k1',
    ]);
  });
}

Map<String, dynamic> _destinationJson() => {
  'id': 'd1',
  'nama': 'Kawah Putih',
  'lokasi': 'Bandung',
  'deskripsi': 'Danau kawah di Jawa Barat.',
  'gambar': 'https://example.com/kawah.jpg',
  'harga_tiket': 25000,
  'kategoriId': 'k1',
};
