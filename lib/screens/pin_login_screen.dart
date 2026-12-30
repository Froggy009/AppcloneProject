import 'package:flutter/material.dart';

import '../data/user_store.dart';
import '../theme/app_theme.dart';
import '../widgets/pin_widgets.dart';
import 'home_screen.dart';

class PinLoginScreen extends StatefulWidget {
  final AppUser user;
  const PinLoginScreen({super.key, required this.user});

  @override
  State<PinLoginScreen> createState() => _PinLoginScreenState();
}

class _PinLoginScreenState extends State<PinLoginScreen> {
  static const _maxAttempts = 5;

  String _value = '';
  String? _error;
  int _wrongAttempts = 0;

  bool get _locked => _wrongAttempts >= _maxAttempts;

  void _onChanged(String v) {
    setState(() {
      _value = v;
      _error = null;
    });
    if (v.length == 6) _verify(v);
  }

  void _verify(String pin) {
    if (UserStore.hashPin(pin) == widget.user.pinHash) {
      UserStore.signIn(widget.user);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
      return;
    }
    _wrongAttempts++;
    setState(() {
      _value = '';
      _error = _locked
          ? 'Too many wrong attempts. Please try again later.'
          : 'Incorrect PIN. ${_maxAttempts - _wrongAttempts} attempts left.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.mint,
              child: Text(user.initials,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.greenDark)),
            ),
            const SizedBox(height: 16),
            Text('Welcome back, ${user.firstName}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(user.maskedPhone, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 24),
            const Text('Enter your 6-digit sign-in PIN'),
            const SizedBox(height: 16),
            PinDots(filled: _value.length, error: _error != null),
            SizedBox(
              height: 40,
              child: Center(
                child: Text(_error ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger)),
              ),
            ),
            const Spacer(),
            PinPad(value: _value, onChanged: _onChanged, enabled: !_locked),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Not you? Use another number'),
            ),
          ],
        ),
      ),
    );
  }
}
