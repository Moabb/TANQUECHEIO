import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_role_screen.dart';
import 'features/auth/auth_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const TanqueCheioApp());
}

class TanqueCheioApp extends StatelessWidget {
  const TanqueCheioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tanque Cheio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const _RootGate(),
    );
  }
}

class _RootGate extends StatefulWidget {
  const _RootGate();

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  final _authService = AuthService();
  UserRole? _overrideRole;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return AuthRoleScreen(
            onAuthenticated: (role) => setState(() => _overrideRole = role),
          );
        }

        if (_overrideRole != null) {
          return _roleHome(_overrideRole!, user);
        }

        return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: _authService.getUserProfile(user.uid),
          builder: (context, profileSnap) {
            if (profileSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final roleStr = profileSnap.data?.data()?['role'] as String?;
            if (roleStr == 'passenger') {
              return _roleHome(UserRole.passenger, user);
            }
            if (roleStr == 'driver') {
              return _roleHome(UserRole.driver, user);
            }

            return AuthRoleScreen(
              onAuthenticated: (role) => setState(() => _overrideRole = role),
            );
          },
        );
      },
    );
  }

  Widget _roleHome(UserRole role, User user) {
    if (role == UserRole.passenger) {
      return _PlaceholderHome(
        title: 'Buscar Caronas',
        subtitle:
            'Modo Passageiro ativo para ${user.email ?? user.uid}. Próxima etapa: lista de caronas por localização e candidatura.',
        onSignOut: () async {
          setState(() => _overrideRole = null);
          await _authService.signOut();
        },
      );
    }

    return _PlaceholderHome(
      title: 'Postos Próximos',
      subtitle:
          'Modo Condutor ativo para ${user.email ?? user.uid}. Próxima etapa: lista de preços, rota interna e caronas.',
      onSignOut: () async {
        setState(() => _overrideRole = null);
        await _authService.signOut();
      },
    );
  }
}

class _PlaceholderHome extends StatelessWidget {
  final String title;
  final String subtitle;
  final Future<void> Function() onSignOut;

  const _PlaceholderHome({
    required this.title,
    required this.subtitle,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            onPressed: onSignOut,
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sair',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(subtitle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}