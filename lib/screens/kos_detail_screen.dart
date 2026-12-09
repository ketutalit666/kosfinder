import 'package:flutter/material.dart';

import '../models/kos.dart';
import '../utils/price_formatter.dart';

/// Layar detail satu kos untuk melihat deskripsi, fasilitas, kontak, dan kamar.
class KosDetailScreen extends StatelessWidget {
  const KosDetailScreen({super.key, required this.kos});

  final Kos kos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(kos.name)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Chip(label: Text(kos.kosType)),
              const SizedBox(width: 8),
              Chip(
                backgroundColor: kos.isFull
                    ? Colors.red.shade50
                    : Colors.green.shade50,
                label: Text(
                  kos.availabilityLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: kos.isFull
                        ? Colors.red.shade700
                        : Colors.green.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${formatRupiah(kos.price)} / bulan',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(kos.area, style: theme.textTheme.bodyLarge)),
            ],
          ),
          const Divider(height: 28),
          Text(
            'Deskripsi',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            kos.description.trim().isEmpty
                ? 'Belum ada deskripsi tambahan.'
                : kos.description,
          ),
          const SizedBox(height: 20),
          Text(
            'Fasilitas',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (kos.facilities.isEmpty)
            const Text('Belum ada informasi fasilitas.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kos.facilities
                  .map((facility) => Chip(label: Text(facility)))
                  .toList(),
            ),
          const SizedBox(height: 20),
          Text(
            'Kontak Pemilik',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Card(
            child: ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: Text(kos.contactPhone),
              subtitle: const Text('Hubungi pemilik secara langsung'),
            ),
          ),
        ],
      ),
    );
  }
}
