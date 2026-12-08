import 'package:flutter/material.dart';

import '../../domain/models/transaksi.dart';
import 'kas_view_model.dart';

class TambahTransaksiScreen extends StatefulWidget {
  const TambahTransaksiScreen({super.key, required this.viewModel});

  final KasViewModel viewModel;

  @override
  State<TambahTransaksiScreen> createState() => _TambahTransaksiScreenState();
}

class _TambahTransaksiScreenState extends State<TambahTransaksiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _keterangan = TextEditingController();
  final _nominal = TextEditingController();
  var _jenis = JenisTransaksi.pemasukan;

  @override
  void dispose() {
    _keterangan.dispose();
    _nominal.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    widget.viewModel
        .tambah(_keterangan.text, int.parse(_nominal.text.trim()), _jenis);
    Navigator.maybePop(context, widget.viewModel.daftar.last);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<JenisTransaksi>(
                key: const Key('input_jenis'),
                segments: const [
                  ButtonSegment(
                      value: JenisTransaksi.pemasukan,
                      label: Text('Pemasukan')),
                  ButtonSegment(
                      value: JenisTransaksi.pengeluaran,
                      label: Text('Pengeluaran')),
                ],
                selected: {_jenis},
                onSelectionChanged: (v) => setState(() => _jenis = v.first),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('input_keterangan'),
                controller: _keterangan,
                decoration: const InputDecoration(labelText: 'Keterangan'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Keterangan wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('input_nominal'),
                controller: _nominal,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
                validator: (v) => widget.viewModel.validasiNominal(v, _jenis),
              ),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('tombol_simpan'),
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52)),
                onPressed: _simpan,
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
