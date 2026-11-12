import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'soft_card.dart';

class AttendanceCodeControl extends StatelessWidget {
  const AttendanceCodeControl({
    super.key,
    this.code = '',
    this.onTap,
    this.label = 'Masukkan kode',
  });
  final String code;
  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final characters = code.padRight(6).substring(0, 6).split('');
    return SizedBox(
      width: 264,
      height: 224,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final size in [218.0, 178.0, 138.0])
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.navy.withValues(
                    alpha: size == 138 ? .12 : .065,
                  ),
                ),
              ),
            ),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            onTap: onTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.center_focus_strong, color: AppColors.navy),
                const SizedBox(height: 8),
                Text(label, style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final character in characters)
                      Container(
                        width: 25,
                        height: 32,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          character.trim(),
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
