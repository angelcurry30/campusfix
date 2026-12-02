import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'services/report_repository.dart';
import 'services/repository_scope.dart';
import 'services/supabase_report_repository.dart';
import 'config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    SupabaseConfig.validate();
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.key,
    );
    runApp(const CampusFixApp());
  } catch (_) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'No se pudo iniciar CampusFix. Comprueba la conexión y la configuración de Supabase.',
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: main,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CampusFixApp extends StatelessWidget {
  const CampusFixApp({super.key, this.repository});
  final ReportRepository? repository;

  @override
  Widget build(BuildContext context) => RepositoryScope(
    repository:
        repository ?? SupabaseReportRepository(Supabase.instance.client),
    child: MaterialApp(
      title: 'CampusFix',
      locale: const Locale('es', 'MX'),
      supportedLocales: const [Locale('es', 'MX')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    ),
  );
}
