class Kategori {
  const Kategori({
    required this.id,
    required this.namaKategori,
    required this.deskripsi,
  });

  final String id;
  final String namaKategori;
  final String deskripsi;

  factory Kategori.fromJson(Map<String, dynamic> json) => Kategori(
    id: _requiredString(json, 'id'),
    namaKategori: _requiredString(json, 'nama_kategori'),
    deskripsi: _requiredString(json, 'deskripsi'),
  );

  Map<String, dynamic> toJson() => {
    'nama_kategori': namaKategori,
    'deskripsi': deskripsi,
  };

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key]?.toString();
    if (value == null || value.isEmpty) {
      throw FormatException('Field "$key" tidak tersedia pada data kategori.');
    }
    return value;
  }
}
