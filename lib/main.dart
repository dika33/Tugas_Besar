import 'package:flutter/material.dart';
import 'data/preferensi.dart';
import 'tampilan/daftar_pengiriman_page.dart';

void main() {
  runApp(const SilogApp());
}

class SilogApp extends StatefulWidget {
  const SilogApp({super.key});

  @override
  State<SilogApp> createState() => _SilogAppState();
}

class _SilogAppState extends State<SilogApp> {
  final _pref = Preferensi();
  bool _modeGelap = false;

  @override
  void initState() {
    super.initState();
    _muatTema();
  }

  Future<void> _muatTema() async {
    final aktif = await _pref.modeGelap();
    if (!mounted) return;
    setState(() => _modeGelap = aktif);
  }

  Future<void> _ubahModeGelap(bool aktif) async {
    await _pref.setModeGelap(aktif);
    if (!mounted) return;
    setState(() => _modeGelap = aktif);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SiLog',
      debugShowCheckedModeBanner: false,
      themeMode: _modeGelap ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF111827),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        cardTheme: const CardThemeData(color: Colors.white, elevation: 0),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF111827),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: DaftarPengirimanPage(
        modeGelap: _modeGelap,
        onUbahModeGelap: _ubahModeGelap,
      ),
    );
  }
}
