import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../core/localization.dart';
import '../../providers/data_providers.dart';
import 'home_dashboard.dart';
import 'customer_khata_screen.dart';
import 'voice_entry_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';

class MainLayout extends ConsumerStatefulWidget {
  const MainLayout({super.key});

  @override
  ConsumerState<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeDashboard(),
    const CustomerKhataScreen(),
    const SizedBox.shrink(), // Placeholder for Voice Entry
    const ReportsScreen(),
    const SettingsScreen(),
  ];

  void _onItemTapped(int index) {
    if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const VoiceEntryScreen()),
      );
    } else {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: AppTranslations.translate('home', lang),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.menu_book),
            label: AppTranslations.translate('khata', lang),
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.mic, size: 36, color: AppTheme.primaryColor),
            label: 'Speak',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bar_chart),
            label: AppTranslations.translate('reports', lang),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: AppTranslations.translate('settings', lang),
          ),
        ],
      ),
    );
  }
}
