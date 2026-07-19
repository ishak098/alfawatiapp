class Stok {
  final int? id;
  final String nama;
  final double hargaBeli;
  final double hargaJual;
  final int jumlahStok;
  final String unit;

  Stok({
    this.id,
    required this.nama,
    required this.hargaBeli,
    required this.hargaJual,
    required this.jumlahStok,
    required this.unit,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'harga_beli': hargaBeli,
      'harga_jual': hargaJual,
      'jumlah_stok': jumlahStok,
      'unit': unit,
    };
  }

  factory Stok.fromMap(Map<String, dynamic> map) {
    return Stok(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      hargaBeli: (map['harga_beli'] as num).toDouble(),
      hargaJual: (map['harga_jual'] as num).toDouble(),
      jumlahStok: map['jumlah_stok'] as int,
      unit: map['unit'] as String,
    );
  }

  Stok copyWith({
    int? id,
    String? nama,
    double? hargaBeli,
    double? hargaJual,
    int? jumlahStok,
    String? unit,
  }) {
    return Stok(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      hargaBeli: hargaBeli ?? this.hargaBeli,
      hargaJual: hargaJual ?? this.hargaJual,
      jumlahStok: jumlahStok ?? this.jumlahStok,
      unit: unit ?? this.unit,
    );
  }
}
