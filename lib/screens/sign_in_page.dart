import 'package:aut_cse464_class_project/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.auth});

  final AuthService auth;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await operation();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'email-already-in-use' || 'account-exists-with-different-credential' =>
          'Try signing in with the method you used to create your account.',
        'invalid-credential' || 'wrong-password' || 'user-not-found' =>
          'Could not sign in. Check your email and password or try Google.',
        'weak-password' => 'Choose a stronger password.',
        'network-request-failed' => 'Check your internet connection and retry.',
        'operation-not-allowed' =>
          'This sign-in method is not enabled in Firebase.',
        'unauthorized-domain' =>
          'This website is not authorized for Firebase sign-in.',
        'popup-blocked' =>
          'Allow pop-ups in your browser to use Google Sign-In.',
        'popup-closed-by-user' || 'cancelled-popup-request' => null,
        _ => 'Authentication failed. Please try again.',
      };
      setState(() => _notice = message);
    } catch (_) {
      if (mounted) {
        setState(() => _notice = 'Authentication failed. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final email = _email.text.trim();
    final password = _password.text;
    _run(
      () =>
          _register
              ? widget.auth.register(email, password)
              : widget.auth.signIn(email, password),
    );
  }

  void _resetPassword() {
    final email = _email.text.trim();
    final error = _validateEmail(email);
    if (error != null) {
      setState(() => _notice = error);
      return;
    }
    _run(() async {
      await widget.auth.resetPassword(email);
      if (mounted) {
        setState(
          () =>
              _notice =
                  'If an account exists, check your email for a reset link.',
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Management')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Form(
            key: _form,
            child: AutofillGroup(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    _register ? 'Create an account' : 'Sign in',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _email,
                    enabled: !_busy,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    enabled: !_busy,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                    autofillHints: [
                      _register
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter your password.';
                      }
                      if (_register && value.length < 6) {
                        return 'Use at least 6 characters.';
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) {
                      if (!_busy) _submit();
                    },
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(
                      _register ? 'Create account' : 'Sign in with email',
                    ),
                  ),
                  if (widget.auth.supportsGoogle)
                    OutlinedButton(
                      onPressed:
                          _busy
                              ? null
                              : () => _run(widget.auth.signInWithGoogle),
                      child: const Text('Continue with Google'),
                    ),
                  if (!_register)
                    TextButton(
                      onPressed: _busy ? null : _resetPassword,
                      child: const Text('Forgot password?'),
                    ),
                  TextButton(
                    onPressed:
                        _busy
                            ? null
                            : () => setState(() {
                              _register = !_register;
                              _notice = null;
                            }),
                    child: Text(
                      _register ? 'Back to sign in' : 'Create an account',
                    ),
                  ),
                  if (_busy) const LinearProgressIndicator(),
                  if (_notice != null)
                    Semantics(liveRegion: true, child: Text(_notice!)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
