import 'models/transaksi.dart';

class KasCalculator {
  const KasCalculator();

  int totalPemasukan(List<Transaksi> daftar) =>
      _total(daftar, JenisTransaksi.pemasukan);

  int totalPengeluaran(List<Transaksi> daftar) =>
      _total(daftar, JenisTransaksi.pengeluaran);

  int hitungSaldo(List<Transaksi> daftar) =>
      totalPemasukan(daftar) - totalPengeluaran(daftar);

  /// Mengembalikan pesan error, atau null jika nominal boleh disimpan.
  String? validasiNominal(int? nominal, JenisTransaksi jenis, int saldo) {
    if (nominal == null) return 'Nominal harus berupa angka bulat';
    if (nominal <= 0) return 'Nominal harus lebih dari 0';
    if (jenis == JenisTransaksi.pengeluaran && nominal > saldo) {
      return 'Pengeluaran melebihi saldo';
    }
    return null;
  }

  int _total(List<Transaksi> daftar, JenisTransaksi jenis) => daftar
      .where((t) => t.jenis == jenis)
      .fold(0, (jumlah, t) => jumlah + t.nominal);
}
