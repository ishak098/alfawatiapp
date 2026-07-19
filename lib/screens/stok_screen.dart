import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/stok.dart';
import '../providers/stok_provider.dart';
import 'input_penjualan_screen.dart';

class StokScreen extends StatelessWidget {
  const StokScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Stok'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search))
        ],
      ),
      body: Consumer<StokProvider>(
        builder: (context, stokProvider, child) {
          if (stokProvider.stokList.isEmpty) {
            return const Center(child: Text('Belum ada data stok.'));
          }
          return ListView.builder(
            itemCount: stokProvider.stokList.length,
            itemBuilder: (context, index) {
              final stok = stokProvider.stokList[index];
              return ListTile(
                title: Text(stok.nama),
                subtitle: Text('Stok: ${stok.jumlahStok} ${stok.unit}'),
                trailing: Text('Rp ${stok.hargaJual.toStringAsFixed(0)}'),
                onTap: () => _showForm(context, stok: stok),
              );
            },
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InputPenjualanScreen()));
            },
            label: const Text('Input Penjualan'),
            icon: const Icon(Icons.point_of_sale),
            heroTag: 'penjualan',
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            onPressed: () => _showForm(context),
            child: const Icon(Icons.add),
            heroTag: 'stok',
          ),
        ],
      ),
    );
  }

  void _showForm(BuildContext context, {Stok? stok}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StokForm(stok: stok),
    );
  }
}

class StokForm extends StatefulWidget {
  final Stok? stok;
  const StokForm({super.key, this.stok});

  @override
  State<StokForm> createState() => _StokFormState();
}

class _StokFormState extends State<StokForm> {
  final _formKey = GlobalKey<FormState>();
  late String _nama;
  late double _hargaBeli;
  late double _hargaJual;
  late int _jumlahStok;
  late String _unit;

  @override
  void initState() {
    super.initState();
    _nama = widget.stok?.nama ?? '';
    _hargaBeli = widget.stok?.hargaBeli ?? 0;
    _hargaJual = widget.stok?.hargaJual ?? 0;
    _jumlahStok = widget.stok?.jumlahStok ?? 0;
    _unit = widget.stok?.unit ?? 'pcs';
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final stokProvider = Provider.of<StokProvider>(context, listen: false);
      final newStok = Stok(
        id: widget.stok?.id,
        nama: _nama,
        hargaBeli: _hargaBeli,
        hargaJual: _hargaJual,
        jumlahStok: _jumlahStok,
        unit: _unit,
      );

      try {
        if (widget.stok == null) {
          await stokProvider.addStok(newStok);
        } else {
          await stokProvider.updateStok(newStok);
        }
        if (mounted) Navigator.of(context).pop();
      } catch (e) {
        // Handle error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    }
  }

  Future<void> _delete() async {
    if (widget.stok != null) {
      final stokProvider = Provider.of<StokProvider>(context, listen: false);
      try {
        await stokProvider.deleteStok(widget.stok!.id!);
        if (mounted) Navigator.of(context).pop();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 20,
        right: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.stok == null ? 'Tambah Stok' : 'Edit Stok',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              TextFormField(
                initialValue: _nama,
                decoration: const InputDecoration(labelText: 'Nama Produk'),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _nama = val!,
              ),
              TextFormField(
                initialValue: _hargaBeli.toString(),
                decoration: const InputDecoration(labelText: 'Harga Beli'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _hargaBeli = double.parse(val!),
              ),
              TextFormField(
                initialValue: _hargaJual.toString(),
                decoration: const InputDecoration(labelText: 'Harga Jual'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _hargaJual = double.parse(val!),
              ),
              TextFormField(
                initialValue: _jumlahStok.toString(),
                decoration: const InputDecoration(labelText: 'Jumlah Stok'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _jumlahStok = int.parse(val!),
              ),
              TextFormField(
                initialValue: _unit,
                decoration: const InputDecoration(labelText: 'Unit (pcs, botol, dll)'),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                onSaved: (val) => _unit = val!,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (widget.stok != null)
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: _delete,
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Simpan'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
