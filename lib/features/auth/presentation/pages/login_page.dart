/// Pantalla de login con validación Dart (regex email, contraseña 8-128, confirmación).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/exceptions/api_error_message.dart';
import '../../../../core/clients/auth_client.dart';
import '../../../../core/models/token_model.dart';
import '../../../../core/storage/secure_storage.dart';
import '../widgets/auth_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _hidePassword = true;
  String? _error;
  final _auth = AuthClient();
  final _storage = SecureStorage();

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _auth.login(
          email: _emailCtrl.text.trim(), password: _passCtrl.text);
      await _storage.saveTokens(TokenModel.fromJson(data));
      if (mounted) context.go('/home');
    } catch (error) {
      if (mounted)
        setState(() {
          _error = apiErrorMessage(error);
        });
    } finally {
      if (mounted)
        setState(() {
          _loading = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Qué bueno verte',
      subtitle: 'Continúa con tu aventura de programación',
      icon: Icons.waving_hand_rounded,
      form: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Inicia sesión',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              Text('Tus cursos y avances te están esperando.',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 20),
              TextFormField(
                controller: _emailCtrl,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email
                ],
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: authInputDecoration(
                    context: context,
                    label: 'Correo electrónico',
                    icon: Icons.mail_outline),
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return 'Ingresa tu correo';
                  if (!_emailRegex.hasMatch(value))
                    return 'Escribe un correo válido';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passCtrl,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                obscureText: _hidePassword,
                onFieldSubmitted: (_) => _submit(),
                decoration: authInputDecoration(
                  context: context,
                  label: 'Contraseña',
                  icon: Icons.lock_outline,
                  suffixIcon: IconButton(
                    tooltip: _hidePassword
                        ? 'Mostrar contraseña'
                        : 'Ocultar contraseña',
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                    icon: Icon(_hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Ingresa tu contraseña';
                  if (v.length < 8 || v.length > 128)
                    return 'Usa entre 8 y 128 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 18),
              if (_error != null) AuthErrorBanner(message: _error!),
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _submit,
                  icon: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.rocket_launch_rounded),
                  label: Text(_loading ? 'Conectando…' : 'Entrar y aprender'),
                ),
              ),
            ],
          ),
        ),
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('¿Primera vez por aquí?'),
          TextButton(
              onPressed: () => context.go('/register'),
              child: const Text('Crea tu cuenta')),
        ],
      ),
    );
  }
}
