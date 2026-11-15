import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class AccountMenuButton extends StatelessWidget {
  const AccountMenuButton({
    super.key,
    required this.name,
    required this.onLogout,
  });

  final String name;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.navy,
    borderRadius: BorderRadius.circular(AppRadii.md),
    clipBehavior: Clip.antiAlias,
    child: PopupMenuButton<String>(
      tooltip: 'Profil dan keluar',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      borderRadius: BorderRadius.circular(AppRadii.md),
      onSelected: (value) {
        if (value == 'logout') onLogout();
      },
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Text(
            name,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 20, color: AppColors.navy),
              SizedBox(width: 10),
              Text('Keluar'),
            ],
          ),
        ),
      ],
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.person_outline_rounded, color: Colors.white, size: 23),
              SizedBox(width: 6),
              Text(
                'Profil',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 2),
              Icon(Icons.expand_more_rounded, color: Colors.white, size: 16),
            ],
          ),
        ),
      ),
    ),
  );
}
