import 'package:flutter/material.dart';

import 'data/repositories/transaksi_repository.dart';
import 'ui/kas/home_screen.dart';
import 'ui/kas/kas_view_model.dart';

void main() => runApp(NusaKasApp(viewModel: KasViewModel(TransaksiRepository())));

class NusaKasApp extends StatelessWidget {
  const NusaKasApp({super.key, required this.viewModel});

  final KasViewModel viewModel;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'NusaKas',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF0A2540),
          scaffoldBackgroundColor: const Color(0xFFF8F9FA),
          appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF8F9FA)),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFEEF0F3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        // Selebar ponsel, termasuk saat dibuka di layar lebar.
        builder: (context, child) => ColoredBox(
          color: const Color(0xFFDDE3F3),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: child,
            ),
          ),
        ),
        home: HomeScreen(viewModel: viewModel),
      );
}
