import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_list_provider.dart';
import '../utils/price_formatter.dart';
import 'kos_form_screen.dart';

/// Layar detail satu kos, termasuk aksi Ubah dan Hapus khusus pemilik kos.
class KosDetailScreen extends StatelessWidget {
  const KosDetailScreen({super.key, required this.kos});

  final Kos kos;

  Future<void> _confirmAndDelete(
    BuildContext context,
    Kos currentKos,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kos?'),
        content: Text('Yakin ingin menghapus "${currentKos.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('confirm_delete_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final provider = context.read<KosListProvider>();
    final success = await provider.removeKos(currentKos.id);
    if (!context.mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kos berhasil dihapus.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.mutationError ?? 'Gagal menghapus kos.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final kosProvider = context.watch<KosListProvider>();
    final currentKos = kosProvider.allItems.cast<Kos?>().firstWhere(
          (item) => item?.id == kos.id,
          orElse: () => kos,
        )!;
    final isOwner = auth.isLoggedIn && auth.currentUser?.id == currentKos.ownerId;

    return Scaffold(
      appBar: AppBar(
        title: Text(currentKos.name),
        actions: [
          if (isOwner) ...[
            IconButton(
              key: const Key('edit_kos_button'),
              tooltip: 'Ubah kos',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => KosFormScreen(existingKos: currentKos),
                  ),
                );
              },
            ),
            IconButton(
              key: const Key('delete_kos_button'),
              tooltip: 'Hapus kos',
              icon: const Icon(Icons.delete_outline),
              onPressed: kosProvider.isSubmitting
                  ? null
                  : () => _confirmAndDelete(context, currentKos),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Chip(label: Text(currentKos.kosType)),
              const SizedBox(width: 8),
              Chip(
                backgroundColor: currentKos.isFull
                    ? Colors.red.shade50
                    : Colors.green.shade50,
                label: Text(
                  currentKos.availabilityLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: currentKos.isFull
                        ? Colors.red.shade700
                        : Colors.green.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${formatRupiah(currentKos.price)} / bulan',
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
              Expanded(
                child: Text(currentKos.area, style: theme.textTheme.bodyLarge),
              ),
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
            currentKos.description.trim().isEmpty
                ? 'Belum ada deskripsi tambahan.'
                : currentKos.description,
          ),
          const SizedBox(height: 20),
          Text(
            'Fasilitas',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (currentKos.facilities.isEmpty)
            const Text('Belum ada informasi fasilitas.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: currentKos.facilities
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
              title: Text(currentKos.contactPhone),
              subtitle: const Text('Hubungi pemilik secara langsung'),
            ),
          ),
        ],
      ),
    );
  }
}
