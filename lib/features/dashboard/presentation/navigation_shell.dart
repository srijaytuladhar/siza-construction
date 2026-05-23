import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/shared/providers.dart';

class NavigationShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const NavigationShell({
    super.key,
    required this.navigationShell,
  });

  void _onTap(context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(context, ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // Check pending notifications count
    final notifs = ref.watch(notificationListProvider);
    final unreadNotifsCount = notifs.where((n) => !n.isRead).length;

    final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;

    return PopScope(
      canPop: !isCurrent || navigationShell.currentIndex == 0,
      onPopInvoked: (didPop) {
        if (didPop) return;
        navigationShell.goBranch(0);
      },
      child: Scaffold(
        extendBody: true, // Let screens flow behind navigation bar
        body: Stack(
          children: [
            navigationShell,
            // Translucent Status bar shading if needed
          ],
        ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20), // floating layout
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
            child: Container(
              height: 74,
              decoration: BoxDecoration(
                color: isDark 
                    ? const Color(0xff121826).withOpacity(0.85) 
                    : Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark 
                      ? Colors.white.withOpacity(0.08) 
                      : Colors.black.withOpacity(0.05),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    context,
                    index: 0,
                    icon: Icons.grid_view_rounded,
                    label: 'Dashboard',
                  ),
                  _buildNavItem(
                    context,
                    index: 1,
                    icon: Icons.account_tree_rounded,
                    label: 'Projects',
                  ),
                  _buildNavItem(
                    context,
                    index: 2,
                    icon: Icons.hub_rounded,
                    label: 'CRM',
                  ),
                  _buildNavItem(
                    context,
                    index: 3,
                    icon: Icons.receipt_long_rounded,
                    label: 'Finance',
                  ),
                  _buildNavItem(
                    context,
                    index: 4,
                    icon: Icons.warehouse_rounded,
                    label: 'Inventory',
                  ),
                  _buildNavItem(
                    context,
                    index: 5,
                    icon: Icons.notifications_none_rounded,
                    label: 'Alerts',
                    badgeCount: unreadNotifsCount,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget _buildNavItem(
    context, {
    required int index,
    required IconData icon,
    required String label,
    int badgeCount = 0,
  }) {
    final isSelected = navigationShell.currentIndex == index;
    final theme = Theme.of(context);
    final activeColor = theme.primaryColor;
    final isDark = theme.brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTap(context, index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? activeColor.withOpacity(0.12) 
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected 
                        ? activeColor 
                        : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                    size: 22,
                  ),
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        badgeCount > 9 ? '9+' : '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected 
                    ? (isDark ? Colors.white : Colors.black) 
                    : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
