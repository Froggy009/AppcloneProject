import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'register_screen.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  // Demo only: a real build sends an SMS and verifies the code server-side.
  static const _demoCode = '123456';
  static const _codeLength = 6;

  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _secondsLeft = 60;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _onChanged(String value) {
    setState(() => _error = null);
    if (value.length == _codeLength) _verify(value);
  }

  void _verify(String code) {
    if (_secondsLeft == 0) {
      setState(() => _error = 'Code expired. Please resend.');
      return;
    }
    if (code == _demoCode) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => RegisterScreen(phone: widget.phone)),
      );
    } else {
      _controller.clear();
      setState(() => _error = 'Invalid verification code');
    }
  }

  void _resend() {
    _controller.clear();
    _startTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('New code sent (demo code: 123456)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.phone;
    final masked = p.length > 4 ? '*******${p.substring(p.length - 4)}' : p;
    return Scaffold(
      appBar: AppBar(title: const Text('OTP Verification')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Looks like you are a new user on GreenPay. You will be directed to the registration process after OTP verification.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 28),
            Container(
              width: 110,
              height: 110,
              decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
              child: const Icon(Icons.sms_outlined, size: 52, color: AppColors.green),
            ),
            const SizedBox(height: 28),
            Text(
              'SMS verification code has been sent to your phone number $masked.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 28),
            const Text('Enter Verification Code',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            _OtpBoxes(
              controller: _controller,
              focusNode: _focus,
              length: _codeLength,
              onChanged: _onChanged,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _secondsLeft == 0 ? _resend : null,
                  child: const Text('Resend code'),
                ),
                Text(
                  _secondsLeft > 0 ? 'The code will expire in ${_secondsLeft}s' : 'Code expired',
                  style: const TextStyle(color: AppColors.green),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Demo mode: use code 123456',
                style: TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

/// Six visual boxes driven by one hidden text field, so typing and paste both work.
class _OtpBoxes extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final int length;
  final ValueChanged<String> onChanged;

  const _OtpBoxes({
    required this.controller,
    required this.focusNode,
    required this.length,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final text = value.text;
        final active = text.length.clamp(0, length - 1);
        return Stack(
          children: [
            Row(
              children: List.generate(length, (i) {
                final focused = focusNode.hasFocus && i == active;
                return Expanded(
                  child: Container(
                    height: 56,
                    margin: EdgeInsets.only(right: i == length - 1 ? 0 : 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: focused ? AppColors.green : const Color(0xFFBFC9C3),
                        width: focused ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      i < text.length ? text[i] : '',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                    ),
                  ),
                );
              }),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  autofocus: true,
                  maxLength: length,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                  onChanged: onChanged,
                  decoration: const InputDecoration(border: InputBorder.none),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
