import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'auth_service.dart';

class AuthRoleScreen extends StatefulWidget {
  final void Function(UserRole role) onAuthenticated;

  const AuthRoleScreen({super.key, required this.onAuthenticated});

  @override
  State<AuthRoleScreen> createState() => _AuthRoleScreenState();
}

class _AuthRoleScreenState extends State<AuthRoleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _loading = false;
  User? _pendingUser;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _loading = true);
    try {
      final cred = await _authService.signInWithGoogle();
      final user = cred.user;
      if (user == null) return;

      _pendingUser = user;
      _nameCtrl.text = user.displayName ?? _nameCtrl.text;
      _emailCtrl.text = user.email ?? _emailCtrl.text;

      final profile = await _authService.getUserProfile(user.uid);
      final existingRole = profile.data()?['role'] as String?;
      final existingPhone = profile.data()?['phone'] as String?;
      if (existingPhone != null && existingPhone.isNotEmpty) {
        _phoneCtrl.text = existingPhone;
      }

      if (!mounted) return;

      if (existingRole == 'driver' || existingRole == 'passenger') {
        final confirmedRole = await _showRoleModal(
          initialRole: existingRole == 'driver'
              ? UserRole.driver
              : UserRole.passenger,
        );
        if (confirmedRole != null) {
          await _persistAndEnter(user: user, role: confirmedRole);
        }
      } else {
        await _openRoleModalForPendingUser();
      }
    } catch (e) {
      _showError('Falha no login com Google: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleManualSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = _authService.currentUser;
    if (user == null) {
      _showError(
        'Entre com sua conta Google primeiro para vincular seu cadastro ao Firebase.',
      );
      return;
    }

    _pendingUser = user;
    await _openRoleModalForPendingUser();
  }

  Future<void> _openRoleModalForPendingUser() async {
    final user = _pendingUser ?? _authService.currentUser;
    if (user == null) return;

    final selectedRole = await _showRoleModal();
    if (selectedRole == null) return;

    setState(() => _loading = true);
    try {
      await _persistAndEnter(user: user, role: selectedRole);
    } catch (e) {
      _showError('Erro ao salvar seu perfil: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _persistAndEnter({
    required User user,
    required UserRole role,
  }) async {
    final name = _nameCtrl.text.trim().isNotEmpty
        ? _nameCtrl.text.trim()
        : (user.displayName ?? 'Usuário');
    final email = _emailCtrl.text.trim().isNotEmpty
        ? _emailCtrl.text.trim()
        : (user.email ?? '');
    final phone = _phoneCtrl.text.trim();

    await _authService.saveUserProfile(
      uid: user.uid,
      name: name,
      email: email,
      phone: phone,
      role: role,
    );

    if (mounted) widget.onAuthenticated(role);
  }

  Future<UserRole?> _showRoleModal({UserRole? initialRole}) {
    UserRole chosen = initialRole ?? UserRole.driver;

    return showDialog<UserRole>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Como você vai usar o Tanque Cheio?',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Escolha seu modo principal agora. Você poderá ajustar depois no perfil.',
                    style: TextStyle(color: Color(0xFF475569), fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  _RoleOptionTile(
                    title: 'Condutor',
                    subtitle:
                        'Ver preços, traçar rota, compartilhar valores e oferecer caronas.',
                    icon: Icons.local_gas_station_rounded,
                    selected: chosen == UserRole.driver,
                    onTap: () => setModalState(() => chosen = UserRole.driver),
                  ),
                  const SizedBox(height: 10),
                  _RoleOptionTile(
                    title: 'Passageiro',
                    subtitle:
                        'Acesso direto para buscar caronas próximas e se candidatar.',
                    icon: Icons.directions_car_rounded,
                    selected: chosen == UserRole.passenger,
                    onTap: () =>
                        setModalState(() => chosen = UserRole.passenger),
                  ),
                ],
              ),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(chosen),
                    child: const Text('Continuar'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.emerald, AppTheme.emeraldDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.local_gas_station_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Tanque Cheio',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Preços reais de combustíveis, rotas internas e caronas.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _handleGoogleSignIn,
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                  label: const Text('Continuar com conta Google'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'Dados do cadastro',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                      ),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nome completo',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Informe seu nome'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Informe um e-mail válido'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Telefone / WhatsApp',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().length < 8)
                      ? 'Informe seu telefone'
                      : null,
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _loading ? null : _handleManualSubmit,
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Salvar e escolher perfil'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFECFDF5) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.emerald : const Color(0xFFCBD5E1),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? AppTheme.emerald : const Color(0xFF475569),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}