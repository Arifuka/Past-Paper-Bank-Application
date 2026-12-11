import 'package:flutter/material.dart';
import 'package:campus_buddy_kict/screen/navigation_bar.dart';

void main() => runApp(const CampusBuddyKictApp());

class CampusBuddyKictApp extends StatelessWidget {
  const CampusBuddyKictApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PaperBank KICT',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D7D75)),
      ),
      home: const PaperBankNavigation(),
    );
  }
}
