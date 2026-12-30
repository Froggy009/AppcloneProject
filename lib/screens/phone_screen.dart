import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/user_store.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/brand_logo.dart';
import 'otp_screen.dart';
import 'pin_login_screen.dart';

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    final phone = _controller.text.replaceAll(' ', '');
    if (!Validators.isValidPhone(phone)) {
      setState(() => _error = 'Enter a valid number starting with 09');
      return;
    }
    final existing = UserStore.findByPhone(phone);
    final Widget next = (existing != null && existing.pinHash.isNotEmpty)
        ? PinLoginScreen(user: existing)
        : OtpScreen(phone: phone);
    Navigator.push(context, MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ClipPath(
            clipper: _WaveClipper(),
            child: Container(
              height: 230,
              width: double.infinity,
              decoration: const BoxDecoration(gradient: AppColors.gradient),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      const Spacer(),
                      const BrandLogo(size: 34),
                      const Spacer(),
                      const Text('ENG', style: TextStyle(color: Colors.white, fontSize: 16)),
                      const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enter Phone Number',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    onChanged: (_) => setState(() => _error = null),
                    onSubmitted: (_) => _next(),
                    decoration: InputDecoration(
                      hintText: '09 7XXX XXXX',
                      errorText: _error,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.cancel_outlined, color: AppColors.green),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _error = null);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(onPressed: _next, child: const Text('Next')),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              children: [
                const Text.rich(
                  TextSpan(
                    text: 'Need Help? ',
                    style: TextStyle(color: AppColors.muted),
                    children: [
                      TextSpan(
                        text: 'Contact Us',
                        style: TextStyle(color: AppColors.greenDark, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text('Version 1.0.0 · Build 3 (single PIN)', style: TextStyle(color: Colors.grey.shade400)),
                Text('© 2026 GreenPay. All Rights Reserved.',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height * 0.75)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.95, size.width * 0.5, size.height * 0.8)
      ..quadraticBezierTo(size.width * 0.8, size.height * 0.62, size.width, size.height * 0.85)
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
