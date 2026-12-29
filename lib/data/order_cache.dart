import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';
import '../model/order.dart';

/// Entri antrean order lokal yang dibuat saat perangkat offline
/// dan menunggu dikirim ulang ke layanan web.
class OrderTertunda {
  final int idLokal;
  final Order order;
  final DateTime dibuatPada;

  const OrderTertunda({
    required this.idLokal,
    required this.order,
    required this.dibuatPada,
  });

  Map<String, Object?> toMap() => {
    ...order.toJson(),
    'dibuatPada': dibuatPada.toIso8601String(),
  };

  factory OrderTertunda.fromMap(int idLokal, Map<String, Object?> map) {
    final waktuMentah = map['dibuatPada'] as String?;
    return OrderTertunda(
      idLokal: idLokal,
      order: Order.fromJson(Map<String, dynamic>.from(map)),
      dibuatPada: waktuMentah != null
          ? DateTime.parse(waktuMentah)
          : DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class OrderCache {
  static final OrderCache instance = OrderCache._();
  OrderCache._();

  /// Konstruktor khusus pengujian (misalnya dengan database in-memory).
  OrderCache.denganDatabase(Database db) : _db = db;

  Database? _db;
  Future<Database>? _membukaDb;

  /// Store khusus salinan daftar order dari server.
  final _store = intMapStoreFactory.store('order');

  /// Store terpisah untuk antrean order lokal yang dibuat saat offline
  /// sehingga tidak pernah terhapus saat [simpanSemua] menyegarkan cache server.
  final _storeTertunda = intMapStoreFactory.store('order_tertunda');

  Future<Database> get _database async {
    if (_db != null) return _db!;
    _membukaDb ??= _bukaDatabase();
    _db = await _membukaDb;
    return _db!;
  }

  Future<Database> _bukaDatabase() async {
    if (kIsWeb) {
      return databaseFactoryWeb.openDatabase('silog.db');
    }
    final dir = await getApplicationDocumentsDirectory();
    return databaseFactoryIo.openDatabase('${dir.path}/silog.db');
  }

  /// Menyimpan daftar order dari server ke cache `'order'`.
  /// Tidak menghapus antrean order offline di store `'order_tertunda'`.
  Future<void> simpanSemua(List<Order> daftar) async {
    final db = await _database;
    await _store.delete(db);
    for (final o in daftar) {
      await _store.add(db, {'id': o.id, ...o.toJson()});
    }
  }

  /// Menambahkan satu order yang sudah tercatat di server ke cache lokal `'order'`.
  Future<Order> tambahOrder(Order order) async {
    final db = await _database;
    final kunci = await _store.add(db, {'id': order.id, ...order.toJson()});
    final idEfektif = order.id ?? kunci;
    if (order.id == null) {
      await _store.record(kunci).update(db, {'id': idEfektif});
    }
    return Order(
      id: idEfektif,
      idPelanggan: order.idPelanggan,
      judul: order.judul,
      keterangan: order.keterangan,
    );
  }

  /// Mengambil daftar salinan cache server dari store `'order'`.
  Future<List<Order>> ambilSemua() async {
    final db = await _database;
    final rekaman = await _store.find(db);
    return rekaman.map((r) => Order.fromJson(r.value)).toList();
  }

  /// Memasukkan order baru yang dibuat saat offline ke antrean `'order_tertunda'`.
  Future<OrderTertunda> tambahOrderTertunda(
    Order order, {
    DateTime? dibuatPada,
  }) async {
    final db = await _database;
    final waktu = dibuatPada ?? DateTime.now();
    final data = {
      ...order.toJson(),
      'dibuatPada': waktu.toIso8601String(),
    };
    final idLokal = await _storeTertunda.add(db, data);
    return OrderTertunda(
      idLokal: idLokal,
      order: Order(
        idPelanggan: order.idPelanggan,
        judul: order.judul,
        keterangan: order.keterangan,
      ),
      dibuatPada: waktu,
    );
  }

  /// Mengambil seluruh antrean order offline yang belum terkirim (urutan FIFO).
  Future<List<OrderTertunda>> ambilOrderTertunda() async {
    final db = await _database;
    final finder = Finder(sortOrders: [SortOrder('dibuatPada')]);
    final rekaman = await _storeTertunda.find(db, finder: finder);
    return rekaman.map((r) => OrderTertunda.fromMap(r.key, r.value)).toList();
  }

  /// Menghitung jumlah order offline yang sedang menunggu sinkronisasi.
  Future<int> hitungOrderTertunda() async {
    final db = await _database;
    return _storeTertunda.count(db);
  }

  /// Memperbarui isi order yang masih berada di antrean offline.
  Future<void> perbaruiOrderTertunda(int idLokal, Order order) async {
    final db = await _database;
    await _storeTertunda.record(idLokal).update(db, order.toJson());
  }

  /// Menghapus satu order dari antrean offline (setelah terkirim ke server atau dibatalkan).
  Future<void> hapusOrderTertunda(int idLokal) async {
    final db = await _database;
    await _storeTertunda.record(idLokal).delete(db);
  }

  Future<void> kosongkan() async {
    final db = await _database;
    await _store.delete(db);
  }

  Future<void> kosongkanTertunda() async {
    final db = await _database;
    await _storeTertunda.delete(db);
  }
}
