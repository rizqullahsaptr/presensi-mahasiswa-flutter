import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class FloatingNavDestination {
  const FloatingNavDestination({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onChanged,
    required this.destinations,
  });
  final int currentIndex;
  final ValueChanged<int> onChanged;
  final List<FloatingNavDestination> destinations;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(32, 8, 32, 18),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.soft,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (var index = 0; index < destinations.length; index++)
                Expanded(
                  child: _NavItem(
                    destination: destinations[index],
                    selected: index == currentIndex,
                    onTap: () => onChanged(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });
  final FloatingNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : AppColors.navy;
    return Semantics(
      label: destination.label,
      selected: selected,
      button: true,
      child: Tooltip(
        message: destination.label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.navyAccent, AppColors.navy],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Icon(destination.icon, size: 23, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
