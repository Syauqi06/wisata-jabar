class Destinasi {
  const Destinasi({
    required this.id,
    required this.nama,
    required this.lokasi,
    required this.deskripsi,
    required this.gambar,
    required this.hargaTiket,
    required this.kategoriId,
  });

  final String id;
  final String nama;
  final String lokasi;
  final String deskripsi;
  final String gambar;
  final num hargaTiket;
  final String kategoriId;

  factory Destinasi.fromJson(Map<String, dynamic> json) => Destinasi(
    id: _requiredString(json, 'id'),
    nama: _requiredString(json, 'nama'),
    lokasi: _requiredString(json, 'lokasi'),
    deskripsi: _requiredString(json, 'deskripsi'),
    gambar: _requiredString(json, 'gambar'),
    hargaTiket: _parsePrice(json['harga_tiket']),
    kategoriId: _requiredString(json, 'kategoriId'),
  );

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'lokasi': lokasi,
    'deskripsi': deskripsi,
    'gambar': gambar,
    'harga_tiket': hargaTiket,
    'kategoriId': kategoriId,
  };

  static num _parsePrice(dynamic value) {
    final price = value is num ? value : num.tryParse(value?.toString() ?? '');
    if (price == null || price < 0) {
      throw const FormatException(
        'harga_tiket harus berupa angka nol atau lebih.',
      );
    }
    return price;
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key]?.toString();
    if (value == null || value.isEmpty) {
      throw FormatException('Field "$key" tidak tersedia pada data destinasi.');
    }
    return value;
  }
}
