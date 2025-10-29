class TiketModel {
  final String? id;
  final String namaPenonton;
  final String tanggalLahir;
  final String jenisTiket;
  final String hargaTiket;
  final String jumlahTiket;
  final String totalHarga;

  TiketModel({
    this.id,
    required this.namaPenonton,
    required this.tanggalLahir,
    required this.jenisTiket,
    required this.hargaTiket,
    required this.jumlahTiket,
    required this.totalHarga,
  });

  // Factory constructor untuk membuat object dari JSON
  factory TiketModel.fromJson(Map<String, dynamic> json) {
    return TiketModel(
      id: json['id']?.toString(),
      namaPenonton: json['nama_penonton'] ?? '',
      tanggalLahir: json['tanggal_lahir'] ?? '',
      jenisTiket: json['jenis_tiket'] ?? '',
      hargaTiket: json['harga_tiket'] ?? '',
      jumlahTiket: json['jumlah_tiket'] ?? '',
      totalHarga: json['total_harga'] ?? '',
    );
  }

  // Method untuk convert object ke JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_penonton': namaPenonton,
      'tanggal_lahir': tanggalLahir,
      'jenis_tiket': jenisTiket,
      'harga_tiket': hargaTiket,
      'jumlah_tiket': jumlahTiket,
      'total_harga': totalHarga,
    };
  }

  // Method untuk copy object dengan perubahan
  TiketModel copyWith({
    String? id,
    String? namaPenonton,
    String? tanggalLahir,
    String? jenisTiket,
    String? hargaTiket,
    String? jumlahTiket,
    String? totalHarga,
  }) {
    return TiketModel(
      id: id ?? this.id,
      namaPenonton: namaPenonton ?? this.namaPenonton,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      jenisTiket: jenisTiket ?? this.jenisTiket,
      hargaTiket: hargaTiket ?? this.hargaTiket,
      jumlahTiket: jumlahTiket ?? this.jumlahTiket,
      totalHarga: totalHarga ?? this.totalHarga,
    );
  }
}