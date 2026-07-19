import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/stok_provider.dart';
import '../database/db_helper.dart';
import '../utils/formatters.dart';
import 'input_penjualan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, double> _ringkasan = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRingkasan();
  }

  Future<void> _loadRingkasan() async {
    setState(() => _isLoading = true);
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 1);
    final ringkasan = await DBHelper.instance.getRingkasan(startOfMonth, endOfMonth);
    if (mounted) {
      setState(() {
        _ringkasan = ringkasan;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: _loadRingkasan,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildGridCards(context),
              const SizedBox(height: 20),
              _buildStokHampirHabis(context),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const InputPenjualanScreen()),
          ).then((_) => _loadRingkasan());
        },
        label: const Text('Input Penjualan'),
        icon: const Icon(Icons.point_of_sale),
        backgroundColor: const Color(0xFF7754F8),
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF7754F8),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Selamat datang 👋',
                          style: TextStyle(color: Color(0xFFE2D8FF), fontSize: 14)),
                      Text('Alfawati',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  InkWell(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.notifications_outlined,
                          color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildMainCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainCard() {
    final pendapatan = _ringkasan['total_harga'] ?? 0;
    final modal = _ringkasan['total_modal'] ?? 0;
    final laba = _ringkasan['total_keuntungan'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Pendapatan Bulan Ini',
                    style: TextStyle(color: Color(0xFFE2D8FF), fontSize: 14)),
                const SizedBox(height: 8),
                Text(formatRupiahSingkat(pendapatan),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Modal Keluar',
                            style: TextStyle(
                                color: Color(0xFFE2D8FF), fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(formatRupiahSingkat(modal),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Laba Bersih',
                            style: TextStyle(
                                color: Color(0xFFE2D8FF), fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(formatRupiahSingkat(laba),
                            style: const TextStyle(
                                color: Color(0xFF4ADE80),
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildGridCards(BuildContext context) {
    final stokProvider = Provider.of<StokProvider>(context);
    final totalProduk = stokProvider.stokList.length;
    final totalStokRendah = stokProvider.stokRendah.length;
    final totalTerjual = (_ringkasan['total_item'] ?? 0).toInt();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _GridCard(
              icon: Icons.inventory_2_outlined,
              value: '$totalProduk',
              label: 'Produk',
              iconColor: Colors.purple,
              bgColor: Colors.purple.shade50),
          const SizedBox(width: 12),
          _GridCard(
              icon: Icons.warning_amber_outlined,
              value: '$totalStokRendah',
              label: 'Stok Rendah',
              iconColor: Colors.amber,
              bgColor: Colors.amber.shade50),
          const SizedBox(width: 12),
          _GridCard(
              icon: Icons.shopping_bag_outlined,
              value: '$totalTerjual',
              label: 'Terjual',
              iconColor: Colors.green,
              bgColor: Colors.green.shade50),
        ],
      ),
    );
  }

  Widget _buildStokHampirHabis(BuildContext context) {
    final stokProvider = Provider.of<StokProvider>(context);
    final stokRendah = stokProvider.stokRendah;

    if (stokRendah.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFEF08A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber, color: Color(0xFFB45309)),
              SizedBox(width: 8),
              Text('Stok Hampir Habis',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF92400E))),
            ],
          ),
          const SizedBox(height: 16),
          ...stokRendah.take(3).map((stok) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shopping_basket_outlined,
                            color: Colors.grey),
                        const SizedBox(width: 12),
                        Text(stok.nama,
                            style: const TextStyle(
                                fontSize: 14, color: Color(0xFF451A03))),
                      ],
                    ),
                    Text('${stok.jumlahStok} ${stok.unit}',
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF92400E))),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _GridCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconColor;
  final Color bgColor;

  const _GridCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(height: 12),
            Text(value,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            Text(label,
                style:
                    const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }
}
