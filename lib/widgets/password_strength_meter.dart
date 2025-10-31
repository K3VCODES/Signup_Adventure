import 'package:flutter/material.dart';

class PasswordStrengthMeter extends StatelessWidget {
  final String password;
  const PasswordStrengthMeter({super.key, required this.password});

  static double score(String p) {
    if (p.isEmpty) return 0;
    double s = 0;
    if (p.length >= 6) s += 0.25;
    if (p.length >= 10) s += 0.25;
    if (RegExp(r'[A-Z]').hasMatch(p)) s += 0.2;
    if (RegExp(r'[0-9]').hasMatch(p)) s += 0.15;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-+=\\/\[\];]').hasMatch(p)) s += 0.15;
    return s.clamp(0.0, 1.0);
  }

  Color _color(double v) {
    // red -> orange -> yellow -> green
    if (v < 0.25) return Colors.red;
    if (v < 0.5) return Colors.orange;
    if (v < 0.75) return Colors.amber;
    return Colors.green;
  }

  String _label(double v) {
    if (v < 0.25) return 'Very Weak';
    if (v < 0.5) return 'Weak';
    if (v < 0.75) return 'Good';
    return 'Strong';
  }

  @override
  Widget build(BuildContext context) {
    final v = score(password);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: v,
          minHeight: 8,
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation<Color>(_color(v)),
        ),
        const SizedBox(height: 6),
        Text('Password Strength: ${_label(v)}',
            style: TextStyle(
              color: _color(v),
              fontWeight: FontWeight.w600,
            )),
      ],
    );
  }
}
