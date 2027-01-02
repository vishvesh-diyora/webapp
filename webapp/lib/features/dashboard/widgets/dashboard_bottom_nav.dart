import 'package:flutter/material.dart';
import 'package:webapp/features/dashboard/dashboard_content_insets.dart';

class DashboardBottomNav extends StatelessWidget {
  const DashboardBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelected,
    this.itemCount = 3,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;
  final int itemCount;

  static const _animDuration = Duration(milliseconds: 300);

  static const _items = [
    _NavItemData(
      label: 'Home',
      icon: Icons.auto_awesome_mosaic_outlined,
      selectedIcon: Icons.auto_awesome_mosaic_rounded,
    ),
    _NavItemData(
      label: 'Sites',
      icon: Icons.language_outlined,
      selectedIcon: Icons.language_rounded,
    ),
    _NavItemData(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final count = itemCount.clamp(1, _items.length);
    final horizontal = DashboardContentInsets.pageHorizontal(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(horizontal.left, 0, horizontal.right, 12),
      child: SizedBox(
        height: 62,
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.14),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: Row(
              children: [
                for (var i = 0; i < count; i++)
                  Expanded(
                    child: _NavSlot(
                      data: _items[i],
                      selected: currentIndex == i,
                      onTap: () => onSelected(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _NavSlot extends StatelessWidget {
  const _NavSlot({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  static const _inactiveIcon = Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: DashboardBottomNav._animDuration,
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    primary.withValues(alpha: 0.2),
                    const Color(0xFF8B5CF6).withValues(alpha: 0.14),
                  ],
                )
              : null,
          color: selected ? null : Colors.transparent,
          border: selected
              ? Border.all(color: primary.withValues(alpha: 0.22))
              : null,
        ),
        alignment: Alignment.center,
        child: selected
            ? _selectedContent(primary)
            : Icon(data.icon, size: 22, color: _inactiveIcon),
      ),
    );
  }

  Widget _selectedContent(Color primary) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(data.selectedIcon, size: 20, color: primary),
            const SizedBox(width: 5),
            Text(
              data.label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: primary,
                letterSpacing: -0.15,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}