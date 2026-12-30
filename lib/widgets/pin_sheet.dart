import 'package:flutter/material.dart';

import '../data/user_store.dart';
import 'pin_widgets.dart';

/// Asks for the sign-in PIN in a bottom sheet. Resolves true only when it matches.
Future<bool> confirmTransferPin(BuildContext context, AppUser user) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _PinSheet(expectedHash: user.pinHash),
  );
  return result ?? false;
}

class _PinSheet extends StatefulWidget {
  final String expectedHash;
  const _PinSheet({required this.expectedHash});

  @override
  State<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends State<_PinSheet> {
  String _value = '';
  String? _error;

  void _onChanged(String v) {
    setState(() {
      _value = v;
      _error = null;
    });
    if (v.length == 6) {
      if (UserStore.hashPin(v) == widget.expectedHash) {
        Navigator.pop(context, true);
      } else {
        setState(() {
          _value = '';
          _error = 'Incorrect transfer PIN';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Enter your PIN to confirm',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          PinDots(filled: _value.length, error: _error != null),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 20),
          PinPad(value: _value, onChanged: _onChanged),
        ],
      ),
    );
  }
}
