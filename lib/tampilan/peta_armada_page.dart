import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../data/layanan_lokasi.dart';
import '../model/pengiriman.dart';

class PetaArmadaPage extends StatefulWidget {
  final List<Pengiriman> daftarPengiriman;

  const PetaArmadaPage({super.key, this.daftarPengiriman = const []});

  @override
  State<PetaArmadaPage> createState() => _PetaArmadaPageState();
}

class _PetaArmadaPageState extends State<PetaArmadaPage> {
  final _layanan = LayananLokasi();
  final _peta = MapController();

  // Titik acuan: Gudang Utama Bandung
  static const _gudang = LatLng(-6.8842, 107.5731);

  LatLng? _posisiSaya;
  String? _pesanError;
  double? _ketelitian;

  Future<void> _bacaPosisi() async {
    setState(() => _pesanError = null);
    try {
      final Position p = await _layanan.posisiSekarang();
      final titik = LatLng(p.latitude, p.longitude);
      setState(() {
        _posisiSaya = titik;
        _ketelitian = p.accuracy;
      });
      _peta.move(titik, 14);
    } on LokasiDitolak catch (e) {
      setState(() => _pesanError = e.pesan);
    } catch (e) {
      setState(() => _pesanError = 'Gagal membaca lokasi: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final jarak = _posisiSaya == null
        ? null
        : _layanan.jarakMeter(
            _gudang.latitude,
            _gudang.longitude,
            _posisiSaya!.latitude,
            _posisiSaya!.longitude,
          );
    final titikDiterima = widget.daftarPengiriman
        .where(
          (p) =>
              p.status == 'Diterima' &&
              p.latitudeDiterima != null &&
              p.longitudeDiterima != null,
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Posisi Armada')),
      body: Column(
        children: [
          if (_pesanError != null)
            Container(
              width: double.infinity,
              color: Colors.red.shade50,
              padding: const EdgeInsets.all(12),
              child: Text(
                _pesanError!,
                style: TextStyle(color: Colors.red.shade900),
              ),
            ),
          Expanded(
            child: FlutterMap(
              mapController: _peta,
              options: const MapOptions(
                initialCenter: _gudang,
                initialZoom: 12,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'id.ac.ulbi.silog',
                ),
                MarkerLayer(
                  markers: [
                    const Marker(
                      point: _gudang,
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.warehouse,
                        size: 36,
                        color: Colors.brown,
                      ),
                    ),
                    if (_posisiSaya != null)
                      Marker(
                        point: _posisiSaya!,
                        width: 44,
                        height: 44,
                        child: const Icon(
                          Icons.local_shipping,
                          size: 36,
                          color: Colors.indigo,
                        ),
                      ),
                    ...titikDiterima.map(
                      (p) => Marker(
                        point: LatLng(
                          p.latitudeDiterima!,
                          p.longitudeDiterima!,
                        ),
                        width: 110,
                        height: 58,
                        child: GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${p.resi} Diterima (${p.latitudeDiterima!.toStringAsFixed(5)}, ${p.longitudeDiterima!.toStringAsFixed(5)})',
                                ),
                              ),
                            );
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 32,
                                color: Colors.green.shade700,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: Colors.green.shade700,
                                  ),
                                ),
                                child: Text(
                                  p.resi,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade900,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_posisiSaya != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [_gudang, _posisiSaya!],
                        strokeWidth: 3,
                        color: Colors.indigo,
                      ),
                    ],
                  ),
                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (_posisiSaya != null) ...[
                  Text(
                    'Koordinat: ${_posisiSaya!.latitude.toStringAsFixed(6)}, '
                    '${_posisiSaya!.longitude.toStringAsFixed(6)}',
                  ),
                  Text('Ketelitian: ${_ketelitian?.toStringAsFixed(0)} meter'),
                  Text(
                    'Jarak dari gudang: '
                    '${(jarak! / 1000).toStringAsFixed(2)} km',
                  ),
                  const SizedBox(height: 8),
                ],
                if (titikDiterima.isNotEmpty) ...[
                  Text(
                    'Titik serah terima (Diterima): ${titikDiterima.length}',
                  ),
                  const SizedBox(height: 6),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _bacaPosisi,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Baca Posisi Saya'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
