import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/stok.dart';

class KeranjangItem {
  final Stok stok;
  int jumlah;
  KeranjangItem({required this.stok, this.jumlah = 1});

  double get subtotal => stok.hargaJual * jumlah;
}

class PenjualanProvider with ChangeNotifier {
  final List<KeranjangItem> _keranjang = [];
  List<KeranjangItem> get keranjang => _keranjang;

  double get total =>
      _keranjang.fold(0, (sum, item) => sum + item.subtotal);

  int get totalItem => _keranjang.fold(0, (sum, item) => sum + item.jumlah);

  void setJumlah(Stok stok, int jumlah) {
    final idx = _keranjang.indexWhere((k) => k.stok.id == stok.id);
    if (idx >= 0) {
      if (jumlah <= 0) {
        _keranjang.removeAt(idx);
      } else {
        // Batasi dengan stok maksimal yang tersedia
        _keranjang[idx].jumlah = jumlah > stok.jumlahStok ? stok.jumlahStok : jumlah;
      }
      notifyListeners();
    }
  }

  void tambahItem(Stok stok) {
    final idx = _keranjang.indexWhere((k) => k.stok.id == stok.id);
    if (idx >= 0) {
      if (_keranjang[idx].jumlah < stok.jumlahStok) {
        _keranjang[idx].jumlah++;
      }
    } else {
      _keranjang.add(KeranjangItem(stok: stok));
    }
    notifyListeners();
  }

  void kurangiItem(Stok stok) {
    final idx = _keranjang.indexWhere((k) => k.stok.id == stok.id);
    if (idx >= 0) {
      _keranjang[idx].jumlah--;
      if (_keranjang[idx].jumlah <= 0) {
        _keranjang.removeAt(idx);
      }
      notifyListeners();
    }
  }

  void hapusItem(Stok stok) {
    _keranjang.removeWhere((k) => k.stok.id == stok.id);
    notifyListeners();
  }

  void kosongkan() {
    _keranjang.clear();
    notifyListeners();
  }

  Future<void> simpanPenjualan() async {
    if (_keranjang.isEmpty) return;
    final data = _keranjang
        .map((k) => (stok: k.stok, jumlah: k.jumlah))
        .toList();
    await DBHelper.instance.insertPenjualan(data);
    kosongkan();
  }
}
