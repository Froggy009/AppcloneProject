import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Row of circles showing how many PIN digits have been entered.
class PinDots extends StatelessWidget {
  final int length;
  final int filled;
  final bool error;

  const PinDots({super.key, this.length = 6, required this.filled, this.error = false});

  @override
  Widget build(BuildContext context) {
    final color = error ? AppColors.danger : AppColors.green;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (i) {
        final on = i < filled;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? color : Colors.transparent,
            border: Border.all(color: color, width: 2),
          ),
        );
      }),
    );
  }
}

/// Numeric keypad. The parent owns the value and receives the new string on every tap.
class PinPad extends StatelessWidget {
  final String value;
  final int length;
  final bool enabled;
  final ValueChanged<String> onChanged;

  const PinPad({
    super.key,
    required this.value,
    required this.onChanged,
    this.length = 6,
    this.enabled = true,
  });

  void _tap(String digit) {
    if (!enabled || value.length >= length) return;
    onChanged(value + digit);
  }

  void _backspace() {
    if (!enabled || value.isEmpty) return;
    onChanged(value.substring(0, value.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'back'],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: row.map(_key).toList(),
            ),
          ),
      ],
    );
  }

  Widget _key(String k) {
    if (k.isEmpty) return const SizedBox(width: 72, height: 72);
    if (k == 'back') {
      return InkWell(
        customBorder: const CircleBorder(),
        onTap: _backspace,
        child: const SizedBox(
          width: 72,
          height: 72,
          child: Icon(Icons.backspace_outlined, color: AppColors.green, size: 26),
        ),
      );
    }
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: () => _tap(k),
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
        child: Text(
          k,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            color: AppColors.greenDark,
          ),
        ),
      ),
    );
  }
}
