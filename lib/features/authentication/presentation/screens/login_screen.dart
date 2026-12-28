import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/common_strings.dart';
import '../../../../core/validation/form_validators.dart';
import '../../domain/authentication_repository.dart';
import '../authentication_destination.dart';
import '../authentication_strings.dart';
import '../providers/authentication_providers.dart';
import '../providers/selected_language_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _isSubmitting = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      final user = await ref
          .read(currentUserProvider.notifier)
          .signIn(email: _email.text, password: _password.text);
      if (!mounted) return;
      ref
          .read(selectedLanguageProvider.notifier)
          .setLanguage(user.preferredLanguage);
      context.go(AuthenticationDestination.forRole(user.role));
    } on AuthenticationException catch (exception) {
      if (!mounted) return;
      setState(() => _error = _messageFor(exception.failure));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = AuthenticationStrings.networkError);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AuthenticationStrings.loginTitle)),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: Key(AuthenticationStrings.email),
                    controller: _email,
                    enabled: !_isSubmitting,
                    decoration: InputDecoration(
                      labelText: AuthenticationStrings.email,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) => FormValidators.email(
                      value,
                      requiredMessage: AuthenticationStrings.requiredEmail,
                      invalidMessage: AuthenticationStrings.invalidEmail,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: Key(AuthenticationStrings.password),
                    controller: _password,
                    enabled: !_isSubmitting,
                    decoration: InputDecoration(
                      labelText: AuthenticationStrings.password,
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? AuthenticationStrings.showPassword
                            : AuthenticationStrings.hidePassword,
                        onPressed: _isSubmitting
                            ? null
                            : () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    obscureText: _obscurePassword,
                    validator: (value) => FormValidators.password(
                      value,
                      requiredMessage: AuthenticationStrings.requiredPassword,
                      shortMessage: AuthenticationStrings.shortPassword,
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      key: const Key('login-error'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('login-submit'),
                    onPressed: _isSubmitting ? null : _signIn,
                    child: _isSubmitting
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(AuthenticationStrings.signingIn),
                            ],
                          )
                        : Text(AuthenticationStrings.signIn),
                  ),
                  TextButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => context.go(RoutePaths.register),
                    child: Text(AuthenticationStrings.noAccount),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

String _messageFor(AuthenticationFailure failure) => switch (failure) {
  AuthenticationFailure.duplicateEmail => AuthenticationStrings.duplicateEmail,
  AuthenticationFailure.invalidCredentials =>
    AuthenticationStrings.invalidCredentials,
  AuthenticationFailure.signInRequired => AuthenticationStrings.signInRequired,
  AuthenticationFailure.unsupportedRole =>
    AuthenticationStrings.unsupportedRole,
  AuthenticationFailure.networkError => AuthenticationStrings.networkError,
  AuthenticationFailure.unknown => CommonStrings.somethingWentWrong,
};
