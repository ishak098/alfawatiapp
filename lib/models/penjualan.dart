class Penjualan {
  final int? id;
  final DateTime tanggal;
  final double totalHarga;
  final double totalModal;
  final double totalKeuntungan;
  final List<ItemPenjualan>? items;

  Penjualan({
    this.id,
    required this.tanggal,
    required this.totalHarga,
    required this.totalModal,
    required this.totalKeuntungan,
    this.items,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tanggal': tanggal.toIso8601String(),
      'total_harga': totalHarga,
      'total_modal': totalModal,
      'total_keuntungan': totalKeuntungan,
    };
  }

  factory Penjualan.fromMap(Map<String, dynamic> map) {
    return Penjualan(
      id: map['id'] as int?,
      tanggal: DateTime.parse(map['tanggal'] as String),
      totalHarga: (map['total_harga'] as num).toDouble(),
      totalModal: (map['total_modal'] as num).toDouble(),
      totalKeuntungan: (map['total_keuntungan'] as num).toDouble(),
    );
  }
}

class ItemPenjualan {
  final int? id;
  final int idPenjualan;
  final int idStok;
  final String namaItem;
  final int jumlah;
  final double hargaJualItem;
  final double hargaBeliItem;

  ItemPenjualan({
    this.id,
    required this.idPenjualan,
    required this.idStok,
    required this.namaItem,
    required this.jumlah,
    required this.hargaJualItem,
    required this.hargaBeliItem,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_penjualan': idPenjualan,
      'id_stok': idStok,
      'nama_item': namaItem,
      'jumlah': jumlah,
      'harga_jual_item': hargaJualItem,
      'harga_beli_item': hargaBeliItem,
    };
  }

  factory ItemPenjualan.fromMap(Map<String, dynamic> map) {
    return ItemPenjualan(
      id: map['id'] as int?,
      idPenjualan: map['id_penjualan'] as int,
      idStok: map['id_stok'] as int,
      namaItem: map['nama_item'] as String,
      jumlah: map['jumlah'] as int,
      hargaJualItem: (map['harga_jual_item'] as num).toDouble(),
      hargaBeliItem: (map['harga_beli_item'] as num).toDouble(),
    );
  }
}
