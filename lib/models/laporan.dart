class Laporan {
  final int? id;
  final String judul;
  final String deskripsi;
  final double latitude;
  final double longitude;
  final String fotoPath;
  final String tanggal;

  Laporan({
    this.id,
    required this.judul,
    required this.deskripsi,
    required this.latitude,
    required this.longitude,
    required this.fotoPath,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'latitude': latitude,
      'longitude': longitude,
      'fotoPath': fotoPath,
      'tanggal': tanggal,
    };
  }

  factory Laporan.fromMap(Map<String, dynamic> map) {
    return Laporan(
      id: map['id'],
      judul: map['judul'],
      deskripsi: map['deskripsi'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      fotoPath: map['fotoPath'],
      tanggal: map['tanggal'],
    );
  }
}