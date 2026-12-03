import 'package:flutter/material.dart';

import 'animals.dart';
import 'app_scope.dart';
import 'models.dart';
import 'progress_store.dart';
import 'screens/root_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final guide = await Guide.load();
  final animals = await AnimalGuide.load();
  final store = await ProgressStore.load();
  runApp(Rdr2App(guide: guide, animals: animals, store: store));
}

class Rdr2App extends StatelessWidget {
  const Rdr2App({
    super.key,
    required this.guide,
    required this.animals,
    required this.store,
  });

  final Guide guide;
  final AnimalGuide animals;
  final ProgressStore store;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      guide: guide,
      animals: animals,
      store: store,
      child: MaterialApp(
        title: 'RDR2 100%',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(),
        home: const RootScreen(),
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
