import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kas/domain/kas_calculator.dart';
import 'package:nusa_kas/domain/models/transaksi.dart';

Transaksi buat(int nominal, JenisTransaksi jenis) => Transaksi(
    id: '$nominal', keterangan: 'Tes', nominal: nominal, jenis: jenis,
    tanggal: DateTime(2026, 12, 8));

void main() {
  const k = KasCalculator();
  const masuk = JenisTransaksi.pemasukan;
  const keluar = JenisTransaksi.pengeluaran;
  final data = [buat(100000, masuk), buat(50000, masuk), buat(30000, keluar)];

  test('saldo daftar kosong adalah 0', () => expect(k.hitungSaldo([]), 0));
  test('total daftar kosong adalah 0', () {
    expect(k.totalPemasukan([]), 0);
    expect(k.totalPengeluaran([]), 0);
  });
  test('menjumlahkan pemasukan', () => expect(k.totalPemasukan(data), 150000));
  test('menjumlahkan pengeluaran',
      () => expect(k.totalPengeluaran(data), 30000));
  test('menghitung saldo', () => expect(k.hitungSaldo(data), 120000));
  test('menolak nominal nol',
      () => expect(k.validasiNominal(0, masuk, 0), isNotNull));
  test('menolak nominal negatif',
      () => expect(k.validasiNominal(-1, masuk, 0), isNotNull));
  test('menerima pengeluaran tepat sama dengan saldo',
      () => expect(k.validasiNominal(5000, keluar, 5000), isNull));
  test('menolak pengeluaran 1 rupiah di atas saldo',
      () => expect(k.validasiNominal(5001, keluar, 5000), isNotNull));
  test('menolak input bukan angka',
      () => expect(k.validasiNominal(null, masuk, 0), isNotNull));
}
