import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.radius = 20,
    this.onTap,
  });
  final String name;
  final double radius;
  final VoidCallback? onTap;

  String get initials {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return '${words.first[0]}${words[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: 'Profil $name',
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.powderBlue,
        child: Text(
          initials,
          style: TextStyle(
            color: AppColors.navy,
            fontSize: radius * .68,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}
