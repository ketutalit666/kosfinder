import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_list_provider.dart';
import '../repositories/kos_repository.dart';

/// Layar form untuk menambah atau mengubah data kos milik pemilik.
class KosFormScreen extends StatefulWidget {
  const KosFormScreen({super.key, this.existingKos});

  final Kos? existingKos;

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _areaController;
  late final TextEditingController _priceController;
  late final TextEditingController _roomsController;
  late final TextEditingController _contactController;
  late final TextEditingController _descriptionController;

  late String _selectedType;
  late Set<String> _selectedFacilities;
  String? _localError;

  bool get _isEditMode => widget.existingKos != null;

  @override
  void initState() {
    super.initState();
    final kos = widget.existingKos;
    _nameController = TextEditingController(text: kos?.name ?? '');
    _areaController = TextEditingController(text: kos?.area ?? '');
    _priceController = TextEditingController(
      text: kos != null ? kos.price.toString() : '',
    );
    _roomsController = TextEditingController(
      text: (kos?.availableRooms ?? 1).toString(),
    );
    _contactController = TextEditingController(text: kos?.contactPhone ?? '');
    _descriptionController = TextEditingController(text: kos?.description ?? '');
    _selectedType = kos?.kosType ?? kKosTypes.first;
    _selectedFacilities = Set<String>.from(kos?.facilities ?? const <String>[]);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _priceController.dispose();
    _roomsController.dispose();
    _contactController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    final kosProvider = context.read<KosListProvider>();
    final user = auth.currentUser;
    if (user == null) {
      setState(() => _localError = 'Silakan login terlebih dahulu.');
      return;
    }

    final parsedPrice = int.tryParse(_priceController.text.trim()) ?? 0;
    final parsedRooms = int.tryParse(_roomsController.text.trim()) ?? -1;

    final payload = KosPayload(
      name: _nameController.text,
      area: _areaController.text,
      kosType: _selectedType,
      price: parsedPrice,
      availableRooms: parsedRooms,
      facilities: _selectedFacilities.toList(),
      description: _descriptionController.text,
      contactPhone: _contactController.text,
    );

    final validation = kosProvider.validateInput(payload);
    if (validation != null) {
      setState(() => _localError = validation);
      return;
    }

    setState(() => _localError = null);
    final success = _isEditMode
        ? await kosProvider.editKos(widget.existingKos!.id, payload)
        : await kosProvider.addKos(payload, ownerId: user.id);

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _localError = kosProvider.mutationError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<KosListProvider>().isSubmitting;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Ubah Data Kos' : 'Tambah Kos Baru'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            key: const Key('kos_name_field'),
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nama Kos *',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('kos_area_field'),
            controller: _areaController,
            decoration: const InputDecoration(
              labelText: 'Area / Lokasi *',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedType,
            decoration: const InputDecoration(
              labelText: 'Tipe Kos *',
              border: OutlineInputBorder(),
            ),
            items: kKosTypes
                .map(
                  (type) => DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedType = value);
              }
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  key: const Key('kos_price_field'),
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Harga / bulan (Rp) *',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  key: const Key('kos_rooms_field'),
                  controller: _roomsController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Kamar *',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('kos_contact_field'),
            controller: _contactController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Nomor Kontak / WA *',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Fasilitas',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: kStandardFacilities.map((facility) {
              final selected = _selectedFacilities.contains(facility);
              return FilterChip(
                label: Text(facility),
                selected: selected,
                onSelected: (checked) {
                  setState(() {
                    if (checked) {
                      _selectedFacilities.add(facility);
                    } else {
                      _selectedFacilities.remove(facility);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('kos_description_field'),
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Deskripsi',
              border: OutlineInputBorder(),
            ),
          ),
          if (_localError != null) ...[
            const SizedBox(height: 12),
            Text(
              _localError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(
            key: const Key('kos_submit_button'),
            onPressed: isSubmitting ? null : _submit,
            child: isSubmitting
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isEditMode ? 'Simpan Perubahan' : 'Simpan Kos'),
          ),
        ],
      ),
    );
  }
}
