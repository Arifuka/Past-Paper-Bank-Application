import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _teal = Color(0xFF0D7D75);
  static const _pageBackground = Color(0xFFF3F6F7);
  static const _textColor = Color(0xFF172033);
  static const _mutedTextColor = Color(0xFF657A99);
  static const _dividerColor = Color(0xFFDCE4EF);

  static const _developers = [
    _Developer(
      name: 'Farhana Huda',
      matricNumber: '2315264',
      responsibilities: 'List, search, filters, sort',
    ),
    _Developer(
      name: 'Farah Syamimi',
      matricNumber: '2316530',
      responsibilities: 'Form, validation, model',
    ),
    _Developer(
      name: 'Nur Naqiyyah Murshidah',
      matricNumber: '2310030',
      responsibilities: 'Detail, delete, favourites',
    ),
    _Developer(
      name: 'Nur Dayana',
      matricNumber: '2314096',
      responsibilities: 'Navigation, storage, empty state',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        title: const Text('About'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 16),
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: _teal,
                  child: Text(
                    'PB',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'PaperBank KICT',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _textColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Version 1.0.0',
                  style: TextStyle(color: _mutedTextColor, fontSize: 14),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Past Paper Bank · Topic 18 · Mobile Development Sec 2',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _mutedTextColor, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: _dividerColor),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 16, bottom: 10),
                        child: Text(
                          'DEVELOPERS',
                          style: TextStyle(
                            color: _mutedTextColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      for (var i = 0; i < _developers.length; i++) ...[
                        if (i > 0)
                          const Divider(height: 1, color: _dividerColor),
                        _DeveloperRow(developer: _developers[i]),
                      ],
                      const SizedBox(height: 2),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeveloperRow extends StatelessWidget {
  const _DeveloperRow({required this.developer});

  final _Developer developer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            developer.name,
            style: const TextStyle(
              color: AboutScreen._textColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${developer.matricNumber} · ${developer.responsibilities}',
            style: const TextStyle(
              color: AboutScreen._mutedTextColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Developer {
  const _Developer({
    required this.name,
    required this.matricNumber,
    required this.responsibilities,
  });

  final String name;
  final String matricNumber;
  final String responsibilities;
}
