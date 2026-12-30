import 'package:flutter/material.dart';

import '../data/user_store.dart';
import '../theme/app_theme.dart';
import '../widgets/pin_widgets.dart';
import 'home_screen.dart';

/// Creates one 6-digit PIN used for both sign-in and transfers.
class SetPinScreen extends StatefulWidget {
  final AppUser draft;
  const SetPinScreen({super.key, required this.draft});

  @override
  State<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends State<SetPinScreen> {
  String _value = '';
  String? _error;
  String? _firstPin;
  bool _saving = false;

  bool get _confirming => _firstPin != null;

  void _onChanged(String v) {
    if (_saving) return;
    setState(() {
      _value = v;
      _error = null;
    });
    if (v.length == 6) {
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted && _value == v) _submit(v);
      });
    }
  }

  void _submit(String v) {
    if (!_confirming) {
      setState(() {
        _firstPin = v;
        _value = '';
      });
      return;
    }
    if (v != _firstPin) {
      setState(() {
        _value = '';
        _error = "PINs don't match. Try again.";
      });
      return;
    }
    _finish(v);
  }

  Future<void> _finish(String pin) async {
    _saving = true;
    final user = widget.draft.copyWith(pinHash: UserStore.hashPin(pin));
    await UserStore.saveUser(user);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set up PIN'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_confirming) {
              setState(() {
                _firstPin = null;
                _value = '';
                _error = null;
              });
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
              child: const Icon(Icons.lock_outline, color: AppColors.green, size: 40),
            ),
            const SizedBox(height: 20),
            Text(
              _confirming ? 'Confirm your PIN' : 'Create your PIN',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Use 6 digits. This PIN signs you in and approves transfers.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 28),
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
            PinPad(value: _value, onChanged: _onChanged),
          ],
        ),
      ),
    );
  }
}
