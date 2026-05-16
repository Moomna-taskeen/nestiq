import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase not deployed or no mapping configured via google-services.json.');
  }

  // Maintaining core NestIQ architecture offline cache layers 
  await Hive.initFlutter();
  await Hive.openBox('nestiq_cache');
  await Hive.openBox('recently_viewed');

  runApp(const ProviderScope(child: NestIQApp()));
}

class NestIQApp extends ConsumerWidget {
  const NestIQApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'NestIQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blueAccent,
        brightness: Brightness.light,
      ),
      routerConfig: router,
    );
  }
}
