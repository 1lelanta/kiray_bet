import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/common_strings.dart';
import '../../../../core/validation/form_validators.dart';
import '../../domain/authentication_repository.dart';
import '../../domain/user_profile.dart';
import '../authentication_destination.dart';
import '../authentication_strings.dart';
import '../providers/authentication_providers.dart';
import '../providers/selected_language_provider.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.tenant;
  String? _error;
  bool _isSubmitting = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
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
          .register(
            name: _name.text,
            email: _email.text,
            phone: _phone.text,
            password: _password.text,
            role: _role,
            preferredLanguage: ref.read(selectedLanguageProvider),
          );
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
    appBar: AppBar(title: Text(AuthenticationStrings.registerTitle)),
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
                    key: Key(AuthenticationStrings.name),
                    controller: _name,
                    enabled: !_isSubmitting,
                    decoration: InputDecoration(
                      labelText: AuthenticationStrings.name,
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (value) => FormValidators.name(
                      value,
                      requiredMessage: AuthenticationStrings.requiredName,
                    ),
                  ),
                  const SizedBox(height: 16),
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
                    key: Key(AuthenticationStrings.phone),
                    controller: _phone,
                    enabled: !_isSubmitting,
                    decoration: InputDecoration(
                      labelText: AuthenticationStrings.phone,
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) => FormValidators.phone(
                      value,
                      requiredMessage: AuthenticationStrings.requiredPhone,
                      invalidMessage: AuthenticationStrings.invalidPhone,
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
                  const SizedBox(height: 16),
                  DropdownButtonFormField<UserRole>(
                    key: Key(AuthenticationStrings.role),
                    initialValue: _role,
                    decoration: InputDecoration(
                      labelText: AuthenticationStrings.role,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: UserRole.tenant,
                        child: Text(AuthenticationStrings.tenant),
                      ),
                      DropdownMenuItem(
                        value: UserRole.owner,
                        child: Text(AuthenticationStrings.owner),
                      ),
                    ],
                    onChanged: _isSubmitting
                        ? null
                        : (value) => setState(() {
                            _role = value ?? UserRole.tenant;
                          }),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      key: const Key('registration-error'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('registration-submit'),
                    onPressed: _isSubmitting ? null : _register,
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
                              Text(AuthenticationStrings.creatingAccount),
                            ],
                          )
                        : Text(AuthenticationStrings.createAccount),
                  ),
                  TextButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => context.go(RoutePaths.login),
                    child: Text(AuthenticationStrings.haveAccount),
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
