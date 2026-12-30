import 'package:flutter/material.dart';

import '../data/user_store.dart';
import '../utils/validators.dart';
import 'set_pin_screen.dart';

class RegisterScreen extends StatefulWidget {
  final String phone;
  const RegisterScreen({super.key, required this.phone});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _dob = TextEditingController();
  final _nrc = TextEditingController();
  final _address = TextEditingController();
  final _referral = TextEditingController();
  DateTime? _dobDate;

  @override
  void dispose() {
    for (final c in [_name, _dob, _nrc, _address, _referral]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dobDate ?? DateTime(now.year - 25, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime(now.year - 18, now.month, now.day),
      helpText: 'Select date of birth',
    );
    if (picked != null) {
      setState(() {
        _dobDate = picked;
        _dob.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    final d = _dobDate!;
    final draft = AppUser(
      phone: widget.phone,
      name: _name.text.trim(),
      dob: '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
      nrc: _nrc.text.trim().toUpperCase(),
      address: _address.text.trim(),
      referral: _referral.text.trim().toUpperCase(),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SetPinScreen(draft: draft)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Phone: ${widget.phone}',
                  style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline)),
                validator: (v) => Validators.required(v, 'Name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dob,
                readOnly: true,
                onTap: _pickDob,
                decoration: const InputDecoration(
                  labelText: 'Date of birth',
                  hintText: 'DD/MM/YYYY',
                  prefixIcon: Icon(Icons.cake_outlined),
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                validator: (_) => _dobDate == null ? 'Date of birth is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nrc,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'NRC',
                  hintText: '12/MAHAYA(N)123456',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) {
                  final r = Validators.required(v, 'NRC');
                  if (r != null) return r;
                  return Validators.isValidNrc(v!)
                      ? null
                      : 'Use format 12/MAHAYA(N)123456';
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _address,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.home_outlined),
                ),
                validator: (v) => Validators.required(v, 'Address'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _referral,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Referral code (optional)',
                  prefixIcon: Icon(Icons.card_giftcard_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  return Validators.isValidReferral(v) ? null : 'Use 4–12 letters or numbers';
                },
              ),
              const SizedBox(height: 28),
              ElevatedButton(onPressed: _continue, child: const Text('Continue')),
            ],
          ),
        ),
      ),
    );
  }
}
