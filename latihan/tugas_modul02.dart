double hitungTotalBerat(List<double> berat) {
  double total = 0;

  for (final nilai in berat) {
    total += nilai;
  }

  return total;
}

double hitungRataRata(List<double> berat) {
  return hitungTotalBerat(berat) / berat.length;
}

double cariTerberat(List<double> berat) {
  double terberat = berat[0];

  for (final nilai in berat) {
    if (nilai > terberat) {
      terberat = nilai;
    }
  }

  return terberat;
}

double cariTerringan(List<double> berat) {
  double terringan = berat[0];

  for (final nilai in berat) {
    if (nilai < terringan) {
      terringan = nilai;
    }
  }

  return terringan;
}

int hitungPaketKecil(List<double> berat) {
  int jumlah = 0;

  for (final nilai in berat) {
    if (nilai <= 5) {
      jumlah++;
    }
  }

  return jumlah;
}

int hitungPaketSedang(List<double> berat) {
  int jumlah = 0;

  for (final nilai in berat) {
    if (nilai > 5 && nilai <= 20) {
      jumlah++;
    }
  }

  return jumlah;
}

int hitungKargo(List<double> berat) {
  int jumlah = 0;

  for (final nilai in berat) {
    if (nilai > 20) {
      jumlah++;
    }
  }

  return jumlah;
}

void main() {
  final List<double> beratKiriman = [3.0, 7.5, 12.0, 4.5, 22.0, 8.0, 2.5, 25.0];

  final total = hitungTotalBerat(beratKiriman);
  final rataRata = hitungRataRata(beratKiriman);
  final terberat = cariTerberat(beratKiriman);
  final terringan = cariTerringan(beratKiriman);

  final paketKecil = hitungPaketKecil(beratKiriman);
  final paketSedang = hitungPaketSedang(beratKiriman);
  final kargo = hitungKargo(beratKiriman);

  print('--- Rekapitulasi Kiriman ---');
  print('Total berat : ${total.toStringAsFixed(2)} kg');
  print('Rata-rata berat : ${rataRata.toStringAsFixed(2)} kg');
  print('Kiriman terberat : $terberat kg');
  print('Kiriman terringan : $terringan kg');

  print('\n--- Jumlah per Kategori ---');
  print('Paket Kecil : $paketKecil');
  print('Paket Sedang : $paketSedang');
  print('Kargo : $kargo');
}
