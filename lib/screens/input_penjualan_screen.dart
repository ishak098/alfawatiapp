import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/stok_provider.dart';
import '../providers/penjualan_provider.dart';
import '../models/stok.dart';
import '../utils/formatters.dart';

class InputPenjualanScreen extends StatelessWidget {
  const InputPenjualanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input Penjualan')),
      body: Column(
        children: [
          Expanded(
            child: Consumer<StokProvider>(
              builder: (context, stokProvider, child) {
                return ListView.builder(
                  itemCount: stokProvider.stokList.length,
                  itemBuilder: (context, index) {
                    final stok = stokProvider.stokList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        title: Text(stok.nama),
                        subtitle: Text('Stok: ${stok.jumlahStok} | Harga: ${formatRupiah(stok.hargaJual)}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.add_shopping_cart),
                          onPressed: stok.jumlahStok > 0
                              ? () {
                                  Provider.of<PenjualanProvider>(context, listen: false).tambahItem(stok);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('${stok.nama} ditambahkan ke keranjang.'),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const KeranjangWidget(),
        ],
      ),
    );
  }
}

class KeranjangWidget extends StatelessWidget {
  const KeranjangWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final penjualanProvider = Provider.of<PenjualanProvider>(context);

    if (penjualanProvider.keranjang.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 4,
      child: SafeArea(
        top: false, // Hanya SafeArea di bawah
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Agar Column tidak expand penuh
            children: [
              ...penjualanProvider.keranjang.map((item) => KeranjangItemTile(item: item)),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total (${penjualanProvider.totalItem} item)', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(formatRupiah(penjualanProvider.total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Konfirmasi Penjualan'),
                        content: Text('Simpan transaksi senilai ${formatRupiah(penjualanProvider.total)}?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Ya, Simpan')),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await penjualanProvider.simpanPenjualan();
                      // Refresh data stok setelah penjualan
                      if (context.mounted) {
                        await Provider.of<StokProvider>(context, listen: false).loadStok();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Penjualan berhasil disimpan!')),
                        );
                      }
                    }
                  },
                  child: const Text('Simpan Penjualan'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class KeranjangItemTile extends StatefulWidget {
  final KeranjangItem item;
  const KeranjangItemTile({super.key, required this.item});

  @override
  State<KeranjangItemTile> createState() => _KeranjangItemTileState();
}

class _KeranjangItemTileState extends State<KeranjangItemTile> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.item.jumlah.toString());
  }

  @override
  void didUpdateWidget(covariant KeranjangItemTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync controller jika jumlah berubah dari eksternal (+/-)
    if (widget.item.jumlah.toString() != _controller.text) {
      _controller.text = widget.item.jumlah.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final penjualanProvider = Provider.of<PenjualanProvider>(context, listen: false);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(widget.item.stok.nama)),
          IconButton(
            onPressed: () => penjualanProvider.kurangiItem(widget.item.stok),
            icon: const Icon(Icons.remove_circle_outline, size: 20),
          ),
          SizedBox(
            width: 50,
            height: 35,
            child: TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(vertical: 8),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                final jumlah = int.tryParse(val) ?? 0;
                penjualanProvider.setJumlah(widget.item.stok, jumlah);
              },
            ),
          ),
          IconButton(
            onPressed: widget.item.jumlah < widget.item.stok.jumlahStok
                ? () => penjualanProvider.tambahItem(widget.item.stok)
                : null,
            icon: const Icon(Icons.add_circle_outline, size: 20),
          ),
          SizedBox(
            width: 80,
            child: Text(formatRupiah(widget.item.subtotal), textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}
