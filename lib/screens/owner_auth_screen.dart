import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/kos_list_provider.dart';
import '../utils/price_formatter.dart';
import 'kos_detail_screen.dart';
import 'kos_form_screen.dart';

/// Layar login, registrasi, dan dashboard ringkas pemilik kos.
class OwnerAuthScreen extends StatefulWidget {
  const OwnerAuthScreen({super.key});

  @override
  State<OwnerAuthScreen> createState() => _OwnerAuthScreenState();
}

class _OwnerAuthScreenState extends State<OwnerAuthScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isRegisterMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthProvider authProvider) async {
    final email = _emailController.text;
    final password = _passwordController.text;
    final success = _isRegisterMode
        ? await authProvider.signUp(email: email, password: password)
        : await authProvider.signIn(email: email, password: password);

    if (!mounted || !success) return;
    _passwordController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isRegisterMode
              ? 'Pendaftaran berhasil. Anda sudah masuk.'
              : 'Login berhasil.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final kosProvider = context.watch<KosListProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Akun Pemilik Kos')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: auth.isLoggedIn
            ? _buildLoggedInView(context, auth, kosProvider)
            : _buildAuthForm(context, auth),
      ),
    );
  }

  Widget _buildLoggedInView(
    BuildContext context,
    AuthProvider auth,
    KosListProvider kosProvider,
  ) {
    final user = auth.currentUser!;
    final myListings = kosProvider.allItems
        .where((kos) => kos.ownerId == user.id)
        .toList();

    return ListView(
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.verified_user_outlined),
            title: const Text('Masuk sebagai Pemilik Kos'),
            subtitle: Text(user.email),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('add_kos_button'),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const KosFormScreen(),
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('Tambah Kos Baru'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const Key('logout_button'),
          onPressed: auth.isLoading ? null : () => auth.signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
        ),
        const Divider(height: 28),
        Text(
          'Kos Milik Saya (${myListings.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (myListings.isEmpty)
          const Text('Anda belum menambahkan kos.')
        else
          ...myListings.map(
            (kos) => Card(
              child: ListTile(
                title: Text(kos.name),
                subtitle: Text(
                  '${kos.area} · ${formatRupiah(kos.price)} · ${kos.availabilityLabel}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => KosDetailScreen(kos: kos),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAuthForm(BuildContext context, AuthProvider auth) {
    return ListView(
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment<bool>(value: false, label: Text('Masuk')),
            ButtonSegment<bool>(value: true, label: Text('Daftar')),
          ],
          selected: {_isRegisterMode},
          onSelectionChanged: (selection) {
            auth.clearError();
            setState(() => _isRegisterMode = selection.first);
          },
        ),
        const SizedBox(height: 20),
        TextField(
          key: const Key('auth_email_field'),
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('auth_password_field'),
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password (min. 6 karakter)',
            border: OutlineInputBorder(),
          ),
        ),
        if (auth.errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            auth.errorMessage!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('auth_submit_button'),
          onPressed: auth.isLoading ? null : () => _submit(auth),
          child: auth.isLoading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_isRegisterMode ? 'Daftar Akun Pemilik' : 'Masuk'),
        ),
      ],
    );
  }
}
