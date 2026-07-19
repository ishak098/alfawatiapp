import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/stok.dart';
import '../models/penjualan.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('toko_kelontong.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE stok (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        harga_beli REAL NOT NULL,
        harga_jual REAL NOT NULL,
        jumlah_stok INTEGER NOT NULL,
        unit TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE penjualan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL,
        total_harga REAL NOT NULL,
        total_modal REAL NOT NULL,
        total_keuntungan REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE item_penjualan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_penjualan INTEGER NOT NULL,
        id_stok INTEGER NOT NULL,
        nama_item TEXT NOT NULL,
        jumlah INTEGER NOT NULL,
        harga_jual_item REAL NOT NULL,
        harga_beli_item REAL NOT NULL,
        FOREIGN KEY (id_penjualan) REFERENCES penjualan (id) ON DELETE CASCADE
      )
    ''');
  }

  // ===== CRUD STOK =====
  Future<int> insertStok(Stok stok) async {
    final db = await database;
    final map = stok.toMap()..remove('id');
    return await db.insert('stok', map);
  }

  Future<List<Stok>> getAllStok() async {
    final db = await database;
    final result = await db.query('stok', orderBy: 'nama ASC');
    return result.map((map) => Stok.fromMap(map)).toList();
  }

  Future<int> updateStok(Stok stok) async {
    final db = await database;
    return await db.update(
      'stok',
      stok.toMap(),
      where: 'id = ?',
      whereArgs: [stok.id],
    );
  }

  Future<int> deleteStok(int id) async {
    final db = await database;
    return await db.delete('stok', where: 'id = ?', whereArgs: [id]);
  }

  // ===== PENJUALAN =====
  /// Simpan penjualan + items dalam satu transaksi, kurangi stok.
  Future<int> insertPenjualan(
      List<({Stok stok, int jumlah})> keranjang) async {
    final db = await database;
    return await db.transaction((txn) async {
      double totalHarga = 0, totalModal = 0;
      for (final item in keranjang) {
        totalHarga += item.stok.hargaJual * item.jumlah;
        totalModal += item.stok.hargaBeli * item.jumlah;
      }
      final idPenjualan = await txn.insert('penjualan', {
        'tanggal': DateTime.now().toIso8601String(),
        'total_harga': totalHarga,
        'total_modal': totalModal,
        'total_keuntungan': totalHarga - totalModal,
      });

      for (final item in keranjang) {
        await txn.insert('item_penjualan', {
          'id_penjualan': idPenjualan,
          'id_stok': item.stok.id,
          'nama_item': item.stok.nama,
          'jumlah': item.jumlah,
          'harga_jual_item': item.stok.hargaJual,
          'harga_beli_item': item.stok.hargaBeli,
        });
        // Kurangi stok
        await txn.rawUpdate(
          'UPDATE stok SET jumlah_stok = jumlah_stok - ? WHERE id = ?',
          [item.jumlah, item.stok.id],
        );
      }
      return idPenjualan;
    });
  }

  /// Penjualan dalam rentang tanggal (inklusif start, eksklusif end).
  Future<List<Penjualan>> getPenjualanByRange(
      DateTime start, DateTime end) async {
    final db = await database;
    final result = await db.query(
      'penjualan',
      where: 'tanggal >= ? AND tanggal < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'tanggal DESC',
    );
    return result.map((map) => Penjualan.fromMap(map)).toList();
  }

  Future<List<ItemPenjualan>> getItemsByPenjualan(int idPenjualan) async {
    final db = await database;
    final result = await db.query(
      'item_penjualan',
      where: 'id_penjualan = ?',
      whereArgs: [idPenjualan],
    );
    return result.map((map) => ItemPenjualan.fromMap(map)).toList();
  }

  /// Hapus transaksi penjualan dan kembalikan stok.
  Future<int> deletePenjualan(int idPenjualan) async {
    final db = await database;
    return await db.transaction((txn) async {
      // Ambil semua items dari penjualan ini
      final items = await txn.query(
        'item_penjualan',
        where: 'id_penjualan = ?',
        whereArgs: [idPenjualan],
      );

      // Kembalikan stok untuk setiap item
      for (final item in items) {
        await txn.rawUpdate(
          'UPDATE stok SET jumlah_stok = jumlah_stok + ? WHERE id = ?',
          [item['jumlah'], item['id_stok']],
        );
      }

      // Hapus penjualan (cascade delete otomatis ke item_penjualan)
      return await txn.delete(
        'penjualan',
        where: 'id = ?',
        whereArgs: [idPenjualan],
      );
    });
  }

  /// Ringkasan: {total_harga, total_modal, total_keuntungan, total_item}
  Future<Map<String, double>> getRingkasan(DateTime start, DateTime end) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT
        COALESCE(SUM(total_harga), 0) AS total_harga,
        COALESCE(SUM(total_modal), 0) AS total_modal,
        COALESCE(SUM(total_keuntungan), 0) AS total_keuntungan
      FROM penjualan
      WHERE tanggal >= ? AND tanggal < ?
    ''', [start.toIso8601String(), end.toIso8601String()]);

    final itemResult = await db.rawQuery('''
      SELECT COALESCE(SUM(ip.jumlah), 0) AS total_item
      FROM item_penjualan ip
      JOIN penjualan p ON p.id = ip.id_penjualan
      WHERE p.tanggal >= ? AND p.tanggal < ?
    ''', [start.toIso8601String(), end.toIso8601String()]);

    final row = result.first;
    return {
      'total_harga': (row['total_harga'] as num).toDouble(),
      'total_modal': (row['total_modal'] as num).toDouble(),
      'total_keuntungan': (row['total_keuntungan'] as num).toDouble(),
      'total_item': (itemResult.first['total_item'] as num).toDouble(),
    };
  }
}
