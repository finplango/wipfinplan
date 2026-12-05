import 'package:flutter/material.dart';

import 'controllers/auth_controller.dart';
import 'controllers/finance_controller.dart';
import 'services/storage_service.dart';
import 'views/screens/auth_screen.dart';
import 'views/screens/home_screen.dart';

class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key, required this.storage, required this.auth});

  final StorageService storage;
  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finance Plan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: _AuthGate(storage: storage, auth: auth),
    );
  }
}

/// Chooses between the login flow and the app, and owns the per-user
/// [FinanceController] so it is created once per session.
class _AuthGate extends StatefulWidget {
  const _AuthGate({required this.storage, required this.auth});

  final StorageService storage;
  final AuthController auth;

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  FinanceController? _finance;
  String? _financeUser;

  FinanceController _financeFor(String username) {
    if (_financeUser != username) {
      _finance?.dispose();
      _finance = FinanceController(widget.storage, username);
      _financeUser = username;
    }
    return _finance!;
  }

  @override
  void dispose() {
    _finance?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.auth,
      builder: (_, __) {
        final user = widget.auth.currentUser;
        if (user == null) {
          _finance?.dispose();
          _finance = null;
          _financeUser = null;
          return AuthScreen(auth: widget.auth);
        }
        return HomeScreen(auth: widget.auth, finance: _financeFor(user));
      },
    );
  }
}
