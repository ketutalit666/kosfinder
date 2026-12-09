import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'providers/kos_list_provider.dart';
import 'repositories/kos_repository.dart';
import 'screens/kos_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isConfigured = await SupabaseConfig.initializeFromEnvironment();
  final kosRepository =
      isConfigured ? SupabaseKosRepository(Supabase.instance.client) : null;

  runApp(
    KosFinderApp(
      kosListProvider: KosListProvider(repository: kosRepository),
    ),
  );
}

/// Root widget aplikasi KosFinder.
class KosFinderApp extends StatelessWidget {
  const KosFinderApp({
    super.key,
    required this.kosListProvider,
  });

  final KosListProvider kosListProvider;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<KosListProvider>.value(
      value: kosListProvider,
      child: MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const KosListScreen(),
      ),
    );
  }
}
