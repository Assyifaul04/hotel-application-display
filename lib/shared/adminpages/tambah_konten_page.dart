import 'package:flutter/material.dart';

class TambahKontenPage extends StatelessWidget {
  const TambahKontenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildPage('Tambah Konten', 'Buat promosi atau info baru.', Icons.add_box);
  }

  Widget _buildPage(String title, String desc, IconData icon) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 50, color: Colors.deepOrange),
              const SizedBox(height: 20),
              Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(desc, style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}
