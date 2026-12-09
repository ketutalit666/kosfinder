import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'providers/auth_provider.dart';
import 'providers/kos_list_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/kos_repository.dart';
import 'screens/kos_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isConfigured = await SupabaseConfig.initializeFromEnvironment();
  final kosRepository =
      isConfigured ? SupabaseKosRepository(Supabase.instance.client) : null;
  final authRepository =
      isConfigured ? SupabaseAuthRepository(Supabase.instance.client) : null;

  runApp(
    KosFinderApp(
      kosListProvider: KosListProvider(repository: kosRepository),
      authProvider: AuthProvider(repository: authRepository),
    ),
  );
}

/// Root widget aplikasi KosFinder.
class KosFinderApp extends StatelessWidget {
  const KosFinderApp({
    super.key,
    required this.kosListProvider,
    this.authProvider,
  });

  final KosListProvider kosListProvider;
  final AuthProvider? authProvider;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<KosListProvider>.value(value: kosListProvider),
        if (authProvider != null)
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider!)
        else
          ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
      ],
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
