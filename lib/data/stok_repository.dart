import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';
import '../model/stok.dart';

class StokRepository {
  static final StokRepository instance = StokRepository._();
  StokRepository._();

  Database? _db;
  final _store = intMapStoreFactory.store('stok');

  Future<Database> get _database async {
    if (_db != null) return _db!;
    if (kIsWeb) {
      _db = await databaseFactoryWeb.openDatabase('silog.db');
    } else {
      final dir = await getApplicationDocumentsDirectory();
      _db = await databaseFactoryIo.openDatabase('${dir.path}/silog.db');
    }
    return _db!;
  }

  /// CREATE
  Future<int> simpan(Stok stok) async {
    final db = await _database;
    return _store.add(db, stok.toMap());
  }

  /// READ - seluruh data, diurutkan berdasarkan nama barang
  Future<List<Stok>> ambilSemua({String? kodeGudang, String? kataKunci}) async {
    final db = await _database;
    final daftarFilter = <Filter>[];
    if (kodeGudang != null) {
      daftarFilter.add(Filter.equals('kodeGudang', kodeGudang));
    }
    if (kataKunci != null && kataKunci.trim().isNotEmpty) {
      final pola = RegExp(
        RegExp.escape(kataKunci.trim()),
        caseSensitive: false,
      );
      daftarFilter.add(Filter.matchesRegExp('namaBarang', pola));
    }
    final Filter? filter = daftarFilter.isEmpty
        ? null
        : (daftarFilter.length == 1
              ? daftarFilter.first
              : Filter.and(daftarFilter));

    final finder = Finder(
      filter: filter,
      sortOrders: [SortOrder('namaBarang')],
    );
    final rekaman = await _store.find(db, finder: finder);
    return rekaman.map((r) => Stok.fromMap(r.key, r.value)).toList();
  }

  /// READ - satu data
  Future<Stok?> ambilSatu(int id) async {
    final db = await _database;
    final nilai = await _store.record(id).get(db);
    return nilai == null ? null : Stok.fromMap(id, nilai);
  }

  /// UPDATE
  Future<void> perbarui(Stok stok) async {
    if (stok.id == null) {
      throw ArgumentError('Data tanpa id tidak dapat diperbarui');
    }
    final db = await _database;
    await _store.record(stok.id!).update(db, stok.toMap());
  }

  /// DELETE
  Future<void> hapus(int id) async {
    final db = await _database;
    await _store.record(id).delete(db);
  }

  Future<int> totalStokGudang(String kodeGudang) async {
    final daftar = await ambilSemua(kodeGudang: kodeGudang);
    return daftar.fold<int>(0, (a, s) => a + s.jumlah);
  }

  Future<void> kosongkan() async {
    final db = await _database;
    await _store.delete(db);
  }

  Future<Stok> tambahStokDariPindai({
    required String kodeBarang,
    required String namaBarang,
    required String kodeGudang,
  }) async {
    final db = await _database;
    final finder = Finder(
      filter: Filter.and([
        Filter.equals('kodeBarang', kodeBarang),
        Filter.equals('kodeGudang', kodeGudang),
      ]),
    );
    final ada = await _store.findFirst(db, finder: finder);
    if (ada != null) {
      final stokLama = Stok.fromMap(ada.key, ada.value);
      final stokBaru = stokLama.salinDengan(jumlah: stokLama.jumlah + 1);
      await perbarui(stokBaru);
      return stokBaru;
    }
    final baru = Stok(
      kodeBarang: kodeBarang,
      namaBarang: namaBarang,
      kodeGudang: kodeGudang,
      jumlah: 1,
      diperbaruiPada: DateTime.now(),
    );
    final id = await simpan(baru);
    return Stok(
      id: id,
      kodeBarang: baru.kodeBarang,
      namaBarang: baru.namaBarang,
      kodeGudang: baru.kodeGudang,
      jumlah: baru.jumlah,
      diperbaruiPada: baru.diperbaruiPada,
    );
  }
}
