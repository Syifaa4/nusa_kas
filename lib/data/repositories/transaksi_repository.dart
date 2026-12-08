import '../../domain/models/transaksi.dart';

/// Penyimpanan di memori: data hilang saat aplikasi ditutup.
class TransaksiRepository {
  final List<Transaksi> _data = [];

  List<Transaksi> ambilSemua() => List.unmodifiable(_data);

  void tambah(Transaksi transaksi) => _data.add(transaksi);

  void hapus(String id) => _data.removeWhere((t) => t.id == id);
}
