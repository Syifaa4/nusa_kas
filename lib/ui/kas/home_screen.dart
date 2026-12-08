import 'package:flutter/material.dart';

import '../../domain/models/transaksi.dart';
import 'kas_view_model.dart';
import 'tambah_transaksi_screen.dart';

const biru = Color(0xFF0A2540);
const hijau = Color(0xFF00A86B);
const merah = Color(0xFFE02424);

String rupiah(int nilai) {
  final angka = nilai.abs().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  return '${nilai < 0 ? '-' : ''}Rp $angka';
}

String tanggal(DateTime t) {
  const bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu',
    'Sep', 'Okt', 'Nov', 'Des'];
  return '${t.day} ${bulan[t.month - 1]} ${t.year}';
}

String jam(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel});

  final KasViewModel viewModel;

  Future<void> _tambah(BuildContext context) async {
    final baru = await Navigator.push<Transaksi>(
      context,
      MaterialPageRoute(
          builder: (_) => TambahTransaksiScreen(viewModel: viewModel)),
    );
    if (baru != null && context.mounted) _struk(context, baru);
  }

  void _struk(BuildContext context, Transaksi t) {
    final masuk = t.jenis == JenisTransaksi.pemasukan;
    Widget baris(String label, String isi) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Colors.black54)),
            const SizedBox(width: 16),
            Expanded(child: Text(isi, textAlign: TextAlign.right)),
          ]),
        );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (sheet) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.check_circle, size: 56, color: masuk ? hijau : merah),
          const SizedBox(height: 8),
          Text(masuk ? 'Setoran kas berhasil' : 'Pengeluaran tercatat'),
          Text(rupiah(t.nominal),
              style:
                  const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
          const Divider(height: 32),
          baris('No. struk',
              'NK-${t.tanggal.millisecondsSinceEpoch ~/ 1000}-${t.id}'),
          baris('Tanggal', tanggal(t.tanggal)),
          baris('Jam', jam(t.tanggal)),
          baris('Jenis', masuk ? 'Pemasukan' : 'Pengeluaran'),
          baris('Keterangan', t.keterangan),
          const Divider(height: 32),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('tombol_tutup_struk'),
              onPressed: () => Navigator.pop(sheet),
              child: const Text('Selesai'),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _ringkasan(String label, int nilai, IconData ikon, Color warna) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            border: Border.all(color: Colors.white24),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            Icon(ikon, color: warna, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text('$label\n${rupiah(nilai)}',
                  style: const TextStyle(color: Colors.white, fontSize: 13)),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NusaKas',
          style: TextStyle(color: biru, fontWeight: FontWeight.w800))),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('tombol_tambah'),
        backgroundColor: biru,
        foregroundColor: Colors.white,
        onPressed: () => _tambah(context),
        icon: const Icon(Icons.add),
        label: const Text('Catat Kas'),
        shape: const StadiumBorder(),
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final daftar = viewModel.daftar.reversed.toList();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [biru, Color(0xFF1B4B7A)]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Saldo kas',
                        style: TextStyle(color: Colors.white)),
                    Text(rupiah(viewModel.saldo),
                        key: const Key('teks_saldo'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Row(children: [
                      _ringkasan('Pemasukan', viewModel.pemasukan,
                          Icons.arrow_downward, const Color(0xFF6EE7B7)),
                      const SizedBox(width: 12),
                      _ringkasan('Pengeluaran', viewModel.pengeluaran,
                          Icons.arrow_upward, const Color(0xFFFCA5A5)),
                    ]),
                  ]),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Riwayat kas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: daftar.isEmpty
                  ? const Center(child: Text('Belum ada transaksi'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                      itemCount: daftar.length,
                      itemBuilder: (context, i) {
                        final t = daftar[i];
                        final masuk = t.jenis == JenisTransaksi.pemasukan;
                        final hariBaru = i == 0 ||
                            tanggal(daftar[i - 1].tanggal) !=
                                tanggal(t.tanggal);
                        return Dismissible(
                          key: ValueKey(t.id),
                          background: Container(
                              color: merah,
                              child: const Icon(Icons.delete,
                                  color: Colors.white)),
                          onDismissed: (_) => viewModel.hapus(t.id),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (hariBaru)
                                  Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Text(tanggal(t.tanggal)),
                                  ),
                                Card(
                                  color: Colors.white,
                                  elevation: 3,
                                  shadowColor: Colors.black26,
                                  child: ListTile(
                                    onTap: () => _struk(context, t),
                                    leading: Icon(
                                        masuk
                                            ? Icons.arrow_downward
                                            : Icons.arrow_upward,
                                        color: masuk ? hijau : merah),
                                    title: Text(t.keterangan),
                                    subtitle:
                                        Text('${tanggal(t.tanggal)}, ${jam(t.tanggal)}'),
                                    trailing: Text(
                                      '${masuk ? '+' : '-'}${rupiah(t.nominal)}',
                                      style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: masuk ? hijau : merah),
                                    ),
                                  ),
                                ),
                              ]),
                        );
                      },
                    ),
            ),
          ]);
        },
      ),
    );
  }
}
