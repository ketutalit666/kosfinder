import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_list_provider.dart';
import '../utils/price_formatter.dart';
import 'about_screen.dart';
import 'kos_detail_screen.dart';
import 'owner_auth_screen.dart';

/// Layar utama pencari kos dengan pencarian nama/area serta filter harga & fasilitas.
class KosListScreen extends StatefulWidget {
  const KosListScreen({super.key});

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<KosListProvider>().loadKos();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _resetAllFilters(KosListProvider provider) {
    _searchController.clear();
    _maxPriceController.clear();
    provider.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosListProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          IconButton(
            key: const Key('owner_account_button'),
            tooltip: auth.isLoggedIn ? 'Akun Pemilik' : 'Login Pemilik',
            icon: Icon(
              auth.isLoggedIn ? Icons.account_circle : Icons.login,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OwnerAuthScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: provider.isLoading ? null : () => provider.loadKos(),
          ),
          IconButton(
            tooltip: 'Tentang',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, KosListProvider provider) {
    if (!provider.isConfigured) {
      return const _StatusMessage(
        icon: Icons.settings_outlined,
        title: 'Konfigurasi Supabase belum diisi',
        description:
            'Jalankan aplikasi dengan --dart-define=SUPABASE_URL=... dan --dart-define=SUPABASE_ANON_KEY=...',
      );
    }

    if (provider.isLoading && provider.allItems.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.allItems.isEmpty) {
      return _StatusMessage(
        icon: Icons.wifi_off_outlined,
        title: 'Tidak dapat memuat data',
        description: provider.errorMessage!,
        actionLabel: 'Coba Lagi',
        onAction: () => provider.loadKos(),
      );
    }

    if (provider.allItems.isEmpty) {
      return _StatusMessage(
        icon: Icons.home_work_outlined,
        title: 'Belum ada data kos',
        description: 'Saat ini belum ada kos yang terdaftar di database.',
        actionLabel: 'Muat Ulang',
        onAction: () => provider.loadKos(),
      );
    }

    return Column(
      children: [
        _FilterPanel(
          searchController: _searchController,
          maxPriceController: _maxPriceController,
          provider: provider,
          onReset: () => _resetAllFilters(provider),
        ),
        Expanded(
          child: provider.items.isEmpty
              ? _StatusMessage(
                  icon: Icons.search_off_outlined,
                  title: 'Tidak ada kos yang sesuai',
                  description:
                      'Ubah kata kunci atau reset filter untuk melihat semua kos.',
                  actionLabel: 'Reset Filter',
                  onAction: () => _resetAllFilters(provider),
                )
              : RefreshIndicator(
                  onRefresh: () => provider.loadKos(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _KosCard(kos: provider.items[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

class _FilterPanel extends StatelessWidget {
  const _FilterPanel({
    required this.searchController,
    required this.maxPriceController,
    required this.provider,
    required this.onReset,
  });

  final TextEditingController searchController;
  final TextEditingController maxPriceController;
  final KosListProvider provider;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    key: const Key('search_kos_field'),
                    controller: searchController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Cari nama atau area',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: provider.updateQuery,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    key: const Key('max_price_field'),
                    controller: maxPriceController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      prefixText: 'Rp ',
                      hintText: 'Maks harga',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      provider.updateMaxPrice(int.tryParse(value.trim()));
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: kStandardFacilities.map((facility) {
                        final selected =
                            provider.filter.selectedFacilities.contains(facility);
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(facility),
                            selected: selected,
                            onSelected: (_) => provider.toggleFacility(facility),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                if (provider.filter.isActive)
                  TextButton(
                    onPressed: onReset,
                    child: const Text('Reset'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KosCard extends StatelessWidget {
  const _KosCard({required this.kos});

  final Kos kos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => KosDetailScreen(kos: kos),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      kos.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Chip(label: Text(kos.kosType)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16),
                  const SizedBox(width: 4),
                  Text(kos.area, style: theme.textTheme.bodyMedium),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${formatRupiah(kos.price)} / bulan',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    kos.availabilityLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: kos.isFull
                          ? Colors.red.shade700
                          : Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(description, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
