import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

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
      width: 320,
      height: 320,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final size in [312.0, 274.0, 236.0])
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF0F3FA),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFFFFFFF),
                    offset: Offset(-5, -5),
                    blurRadius: 11,
                  ),
                  BoxShadow(
                    color: Color(0xFFD9DFEC),
                    offset: Offset(5, 6),
                    blurRadius: 12,
                  ),
                ],
              ),
            ),
          SizedBox(
            width: 202,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.crop_free_rounded,
                  size: 30,
                  color: AppColors.navy,
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: onTap,
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 14, color: AppColors.navy),
                  ),
                ),
                const SizedBox(height: 12),
                Material(
                  color: const Color(0xFFF4F6FC),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  elevation: 3,
                  shadowColor: const Color(0x283F557D),
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final character in characters)
                            Container(
                              width: 23,
                              height: 20,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              alignment: Alignment.center,
                              child: Text(
                                character.trim().isEmpty
                                    ? '—'
                                    : character.trim(),
                                style: const TextStyle(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.navyAccent, AppColors.navy],
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x25344E72),
                        blurRadius: 12,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: 134,
                    height: 44,
                    child: TextButton(
                      onPressed: onTap,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        'Presensi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
