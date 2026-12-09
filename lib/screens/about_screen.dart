import 'package:flutter/material.dart';

/// Halaman informasi aplikasi KosFinder dan identitas pembuat.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'KosFinder v0.1.0',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Aplikasi pencari dan pengelola informasi kos berbasis Flutter dan Supabase.',
            ),
            const SizedBox(height: 20),
            const Card(
              child: ListTile(
                leading: Icon(Icons.person_outline),
                title: Text('Pengembang (SE)'),
                subtitle: Text('2415051050 - I Ketut Alit Junaedi Wardana'),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Batasan versi 1: belum mencakup pembayaran online, chat, ulasan/rating, rekomendasi AI, verifikasi KTP, upload foto, atau peta interaktif.',
            ),
          ],
        ),
      ),
    );
  }
}
