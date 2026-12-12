import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'products_screen.dart';
import 'profile_screen.dart';
import 'report_screen.dart';
import 'today_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // Layar dibuat ulang tiap pindah tab, jadi data selalu segar
    final pages = [
      const TodayScreen(), // Beranda: hari ini + jadwal
      const ProductsScreen(),
      const ReportScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.blush,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.roseDark),
              label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.shopping_bag_outlined),
              selectedIcon: Icon(Icons.shopping_bag, color: AppColors.roseDark),
              label: 'Produk'),
          NavigationDestination(
              icon: Icon(Icons.healing_outlined),
              selectedIcon: Icon(Icons.healing, color: AppColors.roseDark),
              label: 'Lapor'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.roseDark),
              label: 'Profil'),
        ],
      ),
    );
  }
}
