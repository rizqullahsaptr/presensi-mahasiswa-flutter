import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class SoftIconBadge extends StatelessWidget {
  const SoftIconBadge({super.key, required this.icon, this.size = 64});
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFAFBFF), Color(0xFFE8EEF8)],
      ),
      boxShadow: [
        BoxShadow(color: Colors.white, blurRadius: 14, offset: Offset(-4, -4)),
        BoxShadow(
          color: Color(0x1A334C75),
          blurRadius: 16,
          offset: Offset(5, 7),
        ),
      ],
    ),
    child: Icon(icon, color: AppColors.navy, size: size * .43),
  );
}
