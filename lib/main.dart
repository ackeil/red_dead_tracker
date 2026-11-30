import 'package:flutter/material.dart';

import 'app_scope.dart';
import 'models.dart';
import 'progress_store.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final guide = await Guide.load();
  final store = await ProgressStore.load();
  runApp(Rdr2App(guide: guide, store: store));
}

class Rdr2App extends StatelessWidget {
  const Rdr2App({super.key, required this.guide, required this.store});

  final Guide guide;
  final ProgressStore store;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      guide: guide,
      store: store,
      child: MaterialApp(
        title: 'RDR2 100%',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}

ThemeData _buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFFA4161A),
    brightness: Brightness.dark,
  ).copyWith(surface: const Color(0xFF16110E));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFF16110E),
  );
}
