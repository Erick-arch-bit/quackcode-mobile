/// Pantalla de registro con validación Dart.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/exceptions/api_error_message.dart';
import '../../../../core/clients/auth_client.dart';
import '../../../../core/models/token_model.dart';
import '../../../../core/storage/secure_storage.dart';
import '../widgets/auth_shell.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _loading = false;
  bool _hidePassword = true;
  bool _hideConfirmation = true;
  String? _error;
  final _auth = AuthClient();
  final _storage = SecureStorage();

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _auth.register(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        displayName: _nameCtrl.text.trim(),
      );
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
      title: 'Tu aventura empieza aquí',
      subtitle: 'Crea tu cuenta y aprende algo nuevo cada día',
      icon: Icons.celebration_rounded,
      form: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Crea tu cuenta',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              Text('Solo toma un minuto.',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 18),
              TextFormField(
                controller: _nameCtrl,
                autofillHints: const [AutofillHints.name],
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 50,
                decoration: authInputDecoration(
                        context: context,
                        label: 'Nombre',
                        icon: Icons.person_outline)
                    .copyWith(helperText: 'De 2 a 50 caracteres'),
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return 'Escribe cómo te llamamos';
                  if (value.length < 2 || value.length > 50)
                    return 'Tu nombre debe tener de 2 a 50 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailCtrl,
                autofillHints: const [AutofillHints.email],
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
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
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                obscureText: _hidePassword,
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
                ).copyWith(helperText: 'Usa entre 8 y 128 caracteres'),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Crea una contraseña';
                  if (v.length < 8 || v.length > 128)
                    return 'Usa entre 8 y 128 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _confirmCtrl,
                textInputAction: TextInputAction.done,
                obscureText: _hideConfirmation,
                onFieldSubmitted: (_) => _submit(),
                decoration: authInputDecoration(
                  context: context,
                  label: 'Confirma tu contraseña',
                  icon: Icons.verified_user_outlined,
                  suffixIcon: IconButton(
                    tooltip: _hideConfirmation
                        ? 'Mostrar contraseña'
                        : 'Ocultar contraseña',
                    onPressed: () =>
                        setState(() => _hideConfirmation = !_hideConfirmation),
                    icon: Icon(_hideConfirmation
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Confirma tu contraseña';
                  if (v != _passCtrl.text)
                    return 'Las contraseñas no coinciden';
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
                      : const Icon(Icons.auto_awesome_rounded),
                  label: Text(_loading ? 'Creando cuenta…' : 'Crear cuenta'),
                ),
              ),
            ],
          ),
        ),
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('¿Ya tienes cuenta?'),
          TextButton(
              onPressed: () => context.go('/login'),
              child: const Text('Inicia sesión')),
        ],
      ),
    );
  }
}
