import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

// Import providers dan screen yang akan dibuat nanti
import 'providers/stok_provider.dart';
import 'providers/penjualan_provider.dart';
import 'screens/home_screen.dart';
import 'screens/stok_screen.dart';
import 'screens/laporan_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StokProvider()..loadStok()),
        ChangeNotifierProvider(create: (_) => PenjualanProvider()),
        // Provider untuk Laporan bisa ditambahkan di sini jika perlu
      ],
      child: MaterialApp(
        title: 'Toko Kelontong',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7754F8)),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF7754F8),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          // Jika ingin menggunakan font Poppins, pastikan sudah ditambahkan di pubspec.yaml
          // dan file font ada di dalam project.
          // fontFamily: 'Poppins',
        ),
        home: const MainScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // Ganti placeholder dengan screen yang sebenarnya
  static final List<Widget> _widgetOptions = <Widget>[
    const HomeScreen(),
    const StokScreen(),
    const LaporanScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: _onItemTapped,
        indicatorColor: const Color(0xFFE0D8FF),
        selectedIndex: _selectedIndex,
        destinations: const <Widget>[
          NavigationDestination(
            selectedIcon: Icon(Icons.home, color: Color(0xFF6366F1)),
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.inventory_2, color: Color(0xFF6366F1)),
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Stok',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.bar_chart, color: Color(0xFF6366F1)),
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}
