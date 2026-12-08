import 'package:flutter/foundation.dart';

import '../../data/repositories/transaksi_repository.dart';
import '../../domain/kas_calculator.dart';
import '../../domain/models/transaksi.dart';

class KasViewModel extends ChangeNotifier {
  KasViewModel(this._repository, [this._kalkulator = const KasCalculator()]);

  final TransaksiRepository _repository;
  final KasCalculator _kalkulator;
  int _nomor = 0;

  List<Transaksi> get daftar => _repository.ambilSemua();
  int get saldo => _kalkulator.hitungSaldo(daftar);
  int get pemasukan => _kalkulator.totalPemasukan(daftar);
  int get pengeluaran => _kalkulator.totalPengeluaran(daftar);

  String? validasiNominal(String? teks, JenisTransaksi jenis) => _kalkulator
      .validasiNominal(int.tryParse(teks?.trim() ?? ''), jenis, saldo);

  /// Mengembalikan pesan error, atau null jika berhasil disimpan.
  String? tambah(String keterangan, int nominal, JenisTransaksi jenis) {
    final error = _kalkulator.validasiNominal(nominal, jenis, saldo);
    if (error != null) return error;
    _repository.tambah(Transaksi(
      id: '${_nomor++}',
      keterangan: keterangan.trim(),
      nominal: nominal,
      jenis: jenis,
      tanggal: DateTime.now(),
    ));
    notifyListeners();
    return null;
  }

  void hapus(String id) {
    _repository.hapus(id);
    notifyListeners();
  }
}
