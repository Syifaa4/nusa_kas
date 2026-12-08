import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kas/data/repositories/transaksi_repository.dart';
import 'package:nusa_kas/ui/kas/kas_view_model.dart';
import 'package:nusa_kas/ui/kas/tambah_transaksi_screen.dart';

void main() {
  late KasViewModel vm;

  Future<void> buka(WidgetTester tester) async {
    vm = KasViewModel(TransaksiRepository());
    await tester.pumpWidget(
        MaterialApp(home: TambahTransaksiScreen(viewModel: vm)));
  }

  testWidgets('form kosong menampilkan pesan validasi', (tester) async {
    await buka(tester);
    await tester.tap(find.byKey(const Key('tombol_simpan')));
    await tester.pump();

    expect(find.text('Keterangan wajib diisi'), findsOneWidget);
    expect(find.text('Nominal harus berupa angka bulat'), findsOneWidget);
    expect(vm.daftar, isEmpty);
  });

  testWidgets('input valid menyimpan transaksi', (tester) async {
    await buka(tester);
    await tester.enterText(
        find.byKey(const Key('input_keterangan')), 'Iuran anggota');
    await tester.enterText(find.byKey(const Key('input_nominal')), '25000');
    await tester.tap(find.byKey(const Key('tombol_simpan')));
    await tester.pump();

    expect(vm.saldo, 25000);
    expect(vm.daftar.single.keterangan, 'Iuran anggota');
  });
}
