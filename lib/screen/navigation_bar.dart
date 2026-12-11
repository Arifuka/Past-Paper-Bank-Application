import 'package:flutter/material.dart';
import 'package:campus_buddy_kict/screen/about_screen.dart';
import 'package:campus_buddy_kict/screen/paper_screen.dart';

class PaperBankNavigation extends StatefulWidget {
  const PaperBankNavigation({super.key});

  @override
  State<PaperBankNavigation> createState() => _PaperBankNavigationState();
}

class _PaperBankNavigationState extends State<PaperBankNavigation> {
  int _selectedIndex = 0;

  static const _screens = [PaperScreen(), AboutScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Papers',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'About',
          ),
        ],
      ),
    );
  }
}
