import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/db_helper.dart';
import '../models/penjualan.dart';
import '../utils/formatters.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Harian'),
            Tab(text: 'Mingguan'),
            Tab(text: 'Bulanan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _LaporanTab(tipe: _LaporanTipe.harian),
          _LaporanTab(tipe: _LaporanTipe.mingguan),
          _LaporanTab(tipe: _LaporanTipe.bulanan),
        ],
      ),
    );
  }
}

enum _LaporanTipe { harian, mingguan, bulanan }

class _LaporanTab extends StatefulWidget {
  final _LaporanTipe tipe;
  const _LaporanTab({required this.tipe});

  @override
  State<_LaporanTab> createState() => _LaporanTabState();
}

class _LaporanTabState extends State<_LaporanTab> with AutomaticKeepAliveClientMixin {
  Map<String, double> _ringkasan = {};
  List<Penjualan> _penjualanList = [];
  bool _isLoading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => _isLoading = true);
    final now = DateTime.now();
    late DateTime start;
    late DateTime end;

    switch (widget.tipe) {
      case _LaporanTipe.harian:
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
        break;
      case _LaporanTipe.mingguan:
        // Mundur ke Senin minggu ini
        final weekday = now.weekday; // 1=Senin
        start = DateTime(now.year, now.month, now.day - (weekday - 1));
        end = start.add(const Duration(days: 7));
        break;
      case _LaporanTipe.bulanan:
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 1);
        break;
    }

    final ringkasan = await DBHelper.instance.getRingkasan(start, end);
    final list = await DBHelper.instance.getPenjualanByRange(start, end);

    if (mounted) {
      setState(() {
        _ringkasan = ringkasan;
        _penjualanList = list;
        _isLoading = false;
      });
    }
  }

  String _labelPeriode() {
    final now = DateTime.now();
    switch (widget.tipe) {
      case _LaporanTipe.harian:
        return DateFormat('EEEE, dd MMMM yyyy', 'id').format(now);
      case _LaporanTipe.mingguan:
        final weekday = now.weekday;
        final senin = now.subtract(Duration(days: weekday - 1));
        final minggu = senin.add(const Duration(days: 6));
        return '${DateFormat('dd MMM', 'id').format(senin)} - ${DateFormat('dd MMM yyyy', 'id').format(minggu)}';
      case _LaporanTipe.bulanan:
        return DateFormat('MMMM yyyy', 'id').format(now);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final pendapatan = _ringkasan['total_harga'] ?? 0;
    final modal = _ringkasan['total_modal'] ?? 0;
    final keuntungan = _ringkasan['total_keuntungan'] ?? 0;
    final terjual = (_ringkasan['total_item'] ?? 0).toInt();

    return RefreshIndicator(
      onRefresh: loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(_labelPeriode(), style: const TextStyle(fontSize: 14, color: Colors.grey), textAlign: TextAlign.center),
          const SizedBox(height: 16),

          // Kartu Ringkasan
          _RingkasanCard(
            pendapatan: pendapatan,
            modal: modal,
            keuntungan: keuntungan,
            terjual: terjual,
          ),

          const SizedBox(height: 24),
          const Text('Riwayat Transaksi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          if (_penjualanList.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text('Belum ada transaksi.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            ),

          ..._penjualanList.map((p) => _TransaksiTile(penjualan: p)),
        ],
      ),
    );
  }
}

class _RingkasanCard extends StatelessWidget {
  final double pendapatan, modal, keuntungan;
  final int terjual;

  const _RingkasanCard({
    required this.pendapatan,
    required this.modal,
    required this.keuntungan,
    required this.terjual,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _row('Pendapatan', formatRupiah(pendapatan), Colors.blue),
            const SizedBox(height: 12),
            _row('Modal Keluar', formatRupiah(modal), Colors.red),
            const Divider(height: 24),
            _row('Keuntungan', formatRupiah(keuntungan), keuntungan >= 0 ? Colors.green : Colors.red),
            const SizedBox(height: 12),
            _row('Item Terjual', '$terjual', Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}

class _TransaksiTile extends StatefulWidget {
  final Penjualan penjualan;
  const _TransaksiTile({required this.penjualan});

  @override
  State<_TransaksiTile> createState() => _TransaksiTileState();
}

class _TransaksiTileState extends State<_TransaksiTile> {
  bool _expanded = false;
  List<ItemPenjualan>? _items;

  Future<void> _toggleExpand() async {
    if (!_expanded && _items == null) {
      final items = await DBHelper.instance.getItemsByPenjualan(widget.penjualan.id!);
      setState(() {
        _items = items;
        _expanded = true;
      });
    } else {
      setState(() => _expanded = !_expanded);
    }
  }

  Future<void> _showDeleteConfirm(BuildContext context, int idPenjualan) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: const Text('Transaksi akan dihapus dan stok akan dikembalikan. Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        await DBHelper.instance.deletePenjualan(idPenjualan);
        // Refresh laporan
        final laporanTab = context.findAncestorStateOfType<_LaporanTabState>();
        laporanTab?.loadData();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transaksi berhasil dihapus')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.penjualan;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: _toggleExpand,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(DateFormat('dd/MM/yyyy HH:mm').format(p.tanggal), style: const TextStyle(fontSize: 13, color: Colors.grey)),
                  ),
                  Text(formatRupiah(p.totalHarga), style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                    onPressed: () => _showDeleteConfirm(context, p.id!),
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Laba: ${formatRupiah(p.totalKeuntungan)}', style: TextStyle(fontSize: 12, color: p.totalKeuntungan >= 0 ? Colors.green : Colors.red)),
                  Icon(_expanded ? Icons.expand_less : Icons.expand_more, size: 20),
                ],
              ),
              if (_expanded && _items != null) ...[
                const Divider(),
                ..._items!.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${item.namaItem} x${item.jumlah}', style: const TextStyle(fontSize: 13)),
                      Text(formatRupiah(item.hargaJualItem * item.jumlah), style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
