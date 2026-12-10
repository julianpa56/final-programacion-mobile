import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/formato.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await inicializarFormato();
  runApp(
    const ProviderScope(
      child: DolarApp(),
    ),
  );
}
