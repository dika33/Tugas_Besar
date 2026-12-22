import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silog_app/data/penyimpanan_aman.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PenyimpananAman', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
    });

    test('mengembalikan null dan false saat token belum disimpan', () async {
      const penyimpanan = PenyimpananAman();

      expect(await penyimpanan.ambilToken(), isNull);
      expect(await penyimpanan.adaToken(), isFalse);
    });

    test('menyimpan token yang di-trim dan membacanya kembali', () async {
      const penyimpanan = PenyimpananAman();

      await penyimpanan.simpanToken('  slg_token_rahasia_123  ');

      expect(await penyimpanan.ambilToken(), equals('slg_token_rahasia_123'));
      expect(await penyimpanan.adaToken(), isTrue);
    });

    test('menolak token kosong atau hanya spasi', () async {
      const penyimpanan = PenyimpananAman();

      await expectLater(
        () => penyimpanan.simpanToken('   '),
        throwsArgumentError,
      );
      expect(await penyimpanan.adaToken(), isFalse);
    });

    test('menghapus token tersimpan dengan benar', () async {
      const penyimpanan = PenyimpananAman();

      await penyimpanan.simpanToken('slg_token_rahasia_123');
      await penyimpanan.hapusToken();

      expect(await penyimpanan.ambilToken(), isNull);
      expect(await penyimpanan.adaToken(), isFalse);
    });

    test('apiBase default memakai HTTPS', () {
      expect(
        PenyimpananAman.apiBase,
        equals('https://jsonplaceholder.typicode.com'),
      );
      expect(PenyimpananAman.isApiBaseHttps, isTrue);
    });
  });
}
