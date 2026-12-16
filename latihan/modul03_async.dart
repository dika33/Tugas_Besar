final Map<String, String> dataStatusKiriman = {
  'SLG-001': 'Bandung',
  'SLG-002': 'Surabaya',
  'SLG-003': 'Jakarta',
  'SLG-004': 'Makassar',
  'SLG-005': 'Medan',
};

class ResiTidakDitemukan implements Exception {
  final String resi;

  ResiTidakDitemukan(this.resi);
  
  @override
  String toString() => 'Resi $resi tidak ditemukan pada basis data.';
}

Future<String> ambilStatusKiriman(String resi) async {
  // Simulasi jeda jaringan selama dua detik
  await Future.delayed(const Duration(seconds: 2));

  final kota = dataStatusKiriman[resi];

  if (kota == null) {
    throw ResiTidakDitemukan(resi);
  }
  return 'Paket $resi sedang dalam perjalanan menuju $kota.';
}

Future<double> ambilOngkir(String resi) async {
  await Future.delayed(const Duration(seconds: 1));
  return 105400;
}

Future<void> pantauBanyakResi(List<String> datarResi) async {
  final hasil = await Future.wait(
    datarResi.map((resi) async {
      try {
        final status = await ambilStatusKiriman(resi);
        return 'Berhasil: $status';
      } on ResiTidakDitemukan catch (e) {
        return 'Gagal: $e';
      }
    }),
  );

  for (final hasilResi in hasil) {
    print(hasilResi);
  }
}

Future<void> bandingkanWaktu() async {
  final mulai = DateTime.now();

  final hasil = await Future.wait([
    ambilStatusKiriman('SLG-001'),
    ambilOngkir('SLG-001'),
  ]);

  final durasi = DateTime.now().difference(mulai);
  print('Status : ${hasil[0]}');
  print('Ongkir : ${hasil[1]}');
  print('Durasi total: ${durasi.inMilliseconds} ms');
}

Future<void> main() async {
  print('=== Skenario 1: Semua Resi Sah ===');

  await pantauBanyakResi([
    'SLG-001',
    'SLG-002',
    'SLG-003',
    'SLG-004',
    'SLG-005',
  ]);

  print('\n=== Skenario 2: Ada Resi Tidak Sah ===');

  await pantauBanyakResi([
    'SLG-001',
    'SLG-999',
    'SLG-003',
    'SLG-005',
  ]);
}