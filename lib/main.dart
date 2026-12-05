import 'package:flutter/material.dart';

import 'app.dart';
import 'controllers/auth_controller.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.init();
  runApp(FinanceApp(storage: storage, auth: AuthController(storage)));
}
