import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';
import '../model/order.dart';

class OrderCache {
  static final OrderCache instance = OrderCache._();
  OrderCache._();

  Database? _db;
  final _store = intMapStoreFactory.store('order');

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

  Future<void> simpanSemua(List<Order> daftar) async {
    final db = await _database;
    await _store.delete(db);
    for (final o in daftar) {
      await _store.add(db, {'id': o.id, ...o.toJson()});
    }
  }

  Future<List<Order>> ambilSemua() async {
    final db = await _database;
    final rekaman = await _store.find(db);
    return rekaman.map((r) => Order.fromJson(r.value)).toList();
  }
}
