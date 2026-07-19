import 'package:flutter/foundation.dart';
import '../database/db_helper.dart';
import '../models/stok.dart';

class StokProvider with ChangeNotifier {
  List<Stok> _stokList = [];
  List<Stok> get stokList => _stokList;

  List<Stok> get stokRendah =>
      _stokList.where((s) => s.jumlahStok <= 10).toList();

  Future<void> loadStok() async {
    _stokList = await DBHelper.instance.getAllStok();
    notifyListeners();
  }

  Future<void> addStok(Stok stok) async {
    await DBHelper.instance.insertStok(stok);
    await loadStok();
  }

  Future<void> updateStok(Stok stok) async {
    await DBHelper.instance.updateStok(stok);
    await loadStok();
  }

  Future<void> deleteStok(int id) async {
    await DBHelper.instance.deleteStok(id);
    await loadStok();
  }
}
