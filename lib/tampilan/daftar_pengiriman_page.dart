import 'package:flutter/material.dart';
import '../data/data_contoh.dart';
import '../model/pengiriman.dart';
import '../widget/kartu_pengiriman.dart';
import 'detail_pengiriman_page.dart';
import 'form_pengiriman_page.dart';
import 'order_page.dart';
import 'peta_armada_page.dart';
import 'pindai_page.dart';
import 'stok_page.dart';

class DaftarPengirimanPage extends StatefulWidget {
  final bool modeGelap;
  final ValueChanged<bool>? onUbahModeGelap;

  const DaftarPengirimanPage({
    super.key,
    this.modeGelap = false,
    this.onUbahModeGelap,
  });

  @override
  State<DaftarPengirimanPage> createState() => _DaftarPengirimanPageState();
}

class _DaftarPengirimanPageState extends State<DaftarPengirimanPage> {
  late List<Pengiriman> _daftar;
  String _filterStatus = 'Semua';

  @override
  void initState() {
    super.initState();
    _daftar = List<Pengiriman>.from(dataPengiriman);
  }

  List<Pengiriman> get _hasilSaring => _filterStatus == 'Semua'
      ? _daftar
      : _daftar.where((p) => p.status == _filterStatus).toList();

  Future<void> _bukaFormulir() async {
    final hasil = await Navigator.push<Pengiriman>(
      context,
      MaterialPageRoute(
        builder: (_) => FormPengirimanPage(
          daftarResiAda: _daftar.map((p) => p.resi).toList(),
        ),
      ),
    );

    if (hasil != null) {
      setState(() => _daftar.insert(0, hasil));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pengiriman ${hasil.resi} berhasil ditambahkan'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const opsi = ['Semua', 'Menunggu Pickup', 'Dalam Perjalanan', 'Diterima'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengiriman'),
        actions: [
          if (widget.onUbahModeGelap != null)
            IconButton(
              tooltip: widget.modeGelap ? 'Mode Terang' : 'Mode Gelap',
              icon: Icon(
                widget.modeGelap
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
              onPressed: () => widget.onUbahModeGelap!(!widget.modeGelap),
            ),
          IconButton(
            tooltip: 'Pindai Kode Barang',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PindaiPage()),
              );
            },
          ),
          IconButton(
            tooltip: 'Posisi Armada',
            icon: const Icon(Icons.map_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PetaArmadaPage(daftarPengiriman: _daftar),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Order Layanan Web',
            icon: const Icon(Icons.cloud_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderPage()),
              );
            },
          ),
          IconButton(
            tooltip: 'Stok Gudang',
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StokPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: opsi.map((o) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(o),
                    selected: _filterStatus == o,
                    onSelected: (_) => setState(() => _filterStatus = o),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Menampilkan ${_hasilSaring.length} dari ${_daftar.length} data',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF4B5563),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: _hasilSaring.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada data pengiriman',
                      style: TextStyle(color: Color(0xFF6B7280)),
                    ),
                  )
                : ListView.builder(
                    itemCount: _hasilSaring.length,
                    itemBuilder: (context, i) {
                      final item = _hasilSaring[i];
                      return KartuPengiriman(
                        pengiriman: item,
                        onTap: () async {
                          final aksi = await Navigator.push<String>(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DetailPengirimanPage(pengiriman: item),
                            ),
                          );
                          if (aksi == 'HAPUS') {
                            setState(() {
                              _daftar.removeWhere((p) => p.resi == item.resi);
                            });
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Pengiriman ${item.resi} berhasil dihapus',
                                ),
                              ),
                            );
                          } else {
                            setState(() {});
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaFormulir,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Pengiriman Baru'),
      ),
    );
  }
}
