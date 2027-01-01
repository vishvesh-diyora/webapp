import 'package:flutter/material.dart';
import 'package:webapp/app.dart';
import 'package:webapp/core/services/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await PreferencesService.init();

  runApp(const WebApp());
}
