import 'package:flutter/material.dart';
import '../data/order_api.dart';
import '../data/order_cache.dart';
import '../model/order.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _api = OrderApi();
  final _cache = OrderCache.instance;
  final _cariC = TextEditingController();
  late Future<List<Order>> _future;
  String? _pesanPeringatan;
  String _kataKunci = '';

  @override
  void initState() {
    super.initState();
    _future = ambilDenganCadangan();
  }

  @override
  void dispose() {
    _cariC.dispose();
    _api.tutup();
    super.dispose();
  }

  Future<List<Order>> ambilDenganCadangan() async {
    try {
      final daring = await _api.ambilDaftar();
      await _cache.simpanSemua(daring); // simpan salinan lokal
      _pesanPeringatan = null;
      return daring;
    } on GagalApi catch (e) {
      final lokal = await _cache.ambilSemua();
      if (lokal.isEmpty) rethrow;
      _pesanPeringatan = 'Menampilkan data tersimpan. $e';
      return lokal;
    }
  }

  Future<void> _muatUlang() async {
    setState(() => _future = ambilDenganCadangan());
  }

  Future<void> _kirimContoh() async {
    try {
      final hasil = await _api.kirimOrder(
        Order(
          idPelanggan: 7,
          judul: 'Order pengiriman Bandung - Surabaya',
          keterangan: '3 koli, berat total 42 kg, layanan reguler',
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order terkirim dengan id ${hasil.id}')),
      );
    } on GagalApi catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    }
  }

  Future<void> _perbaruiOrder(Order order) async {
    final judulC = TextEditingController(text: order.judul);
    final ketC = TextEditingController(text: order.keterangan);

    final simpan = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Perbarui Order #${order.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: judulC,
              decoration: const InputDecoration(
                labelText: 'Judul Order',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ketC,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Keterangan',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    final judulBaru = judulC.text.trim();
    final ketBaru = ketC.text.trim();
    judulC.dispose();
    ketC.dispose();

    if (simpan != true || judulBaru.isEmpty) return;

    try {
      final hasil = await _api.perbaruiOrder(
        Order(
          id: order.id,
          idPelanggan: order.idPelanggan,
          judul: judulBaru,
          keterangan: ketBaru,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order #${hasil.id} berhasil diperbarui')),
      );
    } on GagalApi catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    }
  }

  Future<void> _hapusOrder(Order order) async {
    if (order.id == null) return;

    final ya = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Order'),
        content: Text('Hapus order #${order.id} (${order.judul})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (ya != true) return;

    try {
      await _api.hapusOrder(order.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order #${order.id} berhasil dihapus')),
      );
    } on GagalApi catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order dari Layanan Web'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _muatUlang),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _cariC,
              decoration: InputDecoration(
                hintText: 'Cari judul order...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _kataKunci.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _cariC.clear();
                          setState(() => _kataKunci = '');
                        },
                      ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) =>
                  setState(() => _kataKunci = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Order>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.cloud_off,
                            size: 56,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _muatUlang,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final data = snapshot.data ?? [];
                if (data.isEmpty) {
                  return const Center(
                    child: Text('Belum ada order yang tercatat'),
                  );
                }

                final hasilSaring = _kataKunci.isEmpty
                    ? data
                    : data
                          .where(
                            (o) => o.judul.toLowerCase().contains(_kataKunci),
                          )
                          .toList();

                return Column(
                  children: [
                    if (_pesanPeringatan != null)
                      Container(
                        width: double.infinity,
                        color: Colors.amber.shade100,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.black87,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _pesanPeringatan!,
                                style: const TextStyle(color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: hasilSaring.isEmpty
                          ? const Center(
                              child: Text(
                                'Tidak ada order yang cocok dengan pencarian',
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _muatUlang,
                              child: ListView.separated(
                                itemCount: hasilSaring.length,
                                separatorBuilder: (_, _) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, i) {
                                  final o = hasilSaring[i];
                                  return ListTile(
                                    leading: CircleAvatar(
                                      child: Text('${o.id}'),
                                    ),
                                    title: Text(
                                      o.judul,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      o.keterangan,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('Plg ${o.idPelanggan}'),
                                        IconButton(
                                          tooltip: 'Perbarui Order',
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 20,
                                          ),
                                          onPressed: () => _perbaruiOrder(o),
                                        ),
                                        IconButton(
                                          tooltip: 'Hapus Order',
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                          ),
                                          onPressed: () => _hapusOrder(o),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _kirimContoh,
        icon: const Icon(Icons.cloud_upload),
        label: const Text('Kirim Order'),
      ),
    );
  }
}
