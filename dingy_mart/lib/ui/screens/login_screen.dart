import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/backend.dart';
import '../../state/session.dart';
import '../widgets/common.dart';

/// Signs in or creates an account, then closes with `true`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.reason});

  final String? reason;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _creating = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final session = context.read<Session>();
    final action = _creating ? session.signUp : session.signIn;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(_email.text.trim(), _password.text);
      if (mounted) Navigator.of(context).pop(true);
    } on ShopException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final title = _creating ? 'Create account' : 'Sign in';
    return Scaffold(
      appBar: AppBar(title: const Text('DingyMart')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: PageWidth(
          max: 400,
          child: Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/illustrations/online_shopping.png',
                    height: 200,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(height: 20),
                  Text(title, style: text.headlineSmall),
                  if (widget.reason != null) Text(widget.reason!),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: (value) =>
                        RegExp(r'^\S+@\S+\.\S+$').hasMatch(value?.trim() ?? '')
                        ? null
                        : 'Enter a valid email address',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    onFieldSubmitted: (_) => _submit(),
                    autofillHints: [
                      _creating
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) => (value?.length ?? 0) < 6
                        ? 'Use at least 6 characters'
                        : null,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(_busy ? 'One moment…' : title),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () => setState(() {
                      _creating = !_creating;
                      _error = null;
                    }),
                    child: Text(
                      _creating
                          ? 'Already have an account? Sign in'
                          : 'New here? Create an account',
                    ),
                  ),
                  if (context.read<Backend>().isDemo)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'This is a demo. Make up any email and password; '
                        'please don’t use a real password.',
                        textAlign: TextAlign.center,
                        style: text.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
