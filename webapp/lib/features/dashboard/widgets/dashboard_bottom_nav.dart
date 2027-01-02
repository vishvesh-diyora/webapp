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

  static const _barColor = Color(0xFF1C1C1E);
  static const _inactiveIcon = Color(0xFF8E8E93);
  static const _activeForeground = Color(0xFF1C1C1E);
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

    return Padding(
      padding: EdgeInsets.fromLTRB(horizontal.left, 0, horizontal.right, 12),
      child: SizedBox(
        height: 62,
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: _barColor,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 10),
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

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.white.withValues(alpha: 0.08),
        highlightColor: Colors.white.withValues(alpha: 0.05),
        child: AnimatedContainer(
          duration: DashboardBottomNav._animDuration,
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          height: 48,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          alignment: Alignment.center,
          child: selected ? _selectedContent() : _inactiveIcon(),
        ),
      ),
    );
  }

  Widget _inactiveIcon() {
    return Icon(
      data.icon,
      size: 22,
      color: DashboardBottomNav._inactiveIcon,
    );
  }

  Widget _selectedContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              data.selectedIcon,
              size: 20,
              color: DashboardBottomNav._activeForeground,
            ),
            const SizedBox(width: 5),
            Text(
              data.label,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: DashboardBottomNav._activeForeground,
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