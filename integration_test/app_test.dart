import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nusa_kas/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('menambah dua transaksi lalu memeriksa saldo', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    Future<void> tekan(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> tambah(String ket, String nominal, {bool keluar = false}) async {
      await tekan(find.byKey(const Key('tombol_tambah')));
      await tester.enterText(find.byKey(const Key('input_keterangan')), ket);
      await tester.enterText(find.byKey(const Key('input_nominal')), nominal);
      if (keluar) {
        await tekan(find.text('Pengeluaran'));
      }
      await tekan(find.byKey(const Key('tombol_simpan')));
      await tekan(find.byKey(const Key('tombol_tutup_struk')));
    }

    await tambah('Iuran anggota', '100000');
    await tambah('Beli spidol', '30000', keluar: true);

    final saldo = tester.widget<Text>(find.byKey(const Key('teks_saldo')));
    expect(saldo.data, 'Rp 70.000');
  });
}
