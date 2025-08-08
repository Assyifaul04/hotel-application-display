//bootom_nav_bar.dart
import 'package:flutter/material.dart';

/// Custom Bottom Navigation Bar untuk User dan Admin
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final bool isAdmin;
  final bool isGuest;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isAdmin,
    required this.isGuest,
  });

  @override
  Widget build(BuildContext context) {
    // Daftar item navigasi untuk user
    final userItems = [
      _NavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        label: 'Beranda',
        index: 0,
      ),
      _NavItem(
        icon: Icons.meeting_room_outlined,
        activeIcon: Icons.meeting_room,
        label: 'Room',
        index: 1,
      ),
      _NavItem(
        icon: Icons.book_online_outlined,
        activeIcon: Icons.book_online,
        label: 'Booking',
        index: 2,
      ),
      _NavItem(
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        label: 'Profile',
        index: 3,
      ),
    ];

    // Daftar item navigasi untuk admin
    final adminItems = [
      _NavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        label: 'Beranda',
        index: 0,
      ),
      _NavItem(
        icon: Icons.meeting_room_outlined,
        activeIcon: Icons.meeting_room,
        label: 'Room Data',
        index: 1,
      ),
      _NavItem(
        icon: Icons.add_circle_outline,
        activeIcon: Icons.add_circle,
        label: 'Add',
        index: 2,
        isSpecial: true,
      ),
      _NavItem(
        icon: Icons.book_online_outlined,
        activeIcon: Icons.book_online,
        label: 'Booking List',
        index: 3,
      ),
      _NavItem(
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        label: 'Profile',
        index: 4,
      ),
    ];

    final items = isAdmin ? adminItems : userItems;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 65,
            maxHeight: 80,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((item) {
              final isActive = currentIndex == item.index;
              
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(item.index),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon dengan animasi dan styling khusus
                        Flexible(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: EdgeInsets.all(item.isSpecial && isActive ? 4 : 3),
                            decoration: BoxDecoration(
                              color: item.isSpecial
                                  ? (isActive ? Colors.deepOrange : Colors.deepOrange.withOpacity(0.1))
                                  : (isActive ? Colors.deepOrange.withOpacity(0.15) : Colors.transparent),
                              borderRadius: BorderRadius.circular(item.isSpecial ? 16 : 10),
                            ),
                            child: Icon(
                              isActive ? item.activeIcon : item.icon,
                              color: item.isSpecial
                                  ? (isActive ? Colors.white : Colors.deepOrange)
                                  : (isActive ? Colors.deepOrange : Colors.grey.shade600),
                              size: item.isSpecial ? 22 : 20,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 1),
                        
                        // Label dengan animasi
                        Flexible(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                              color: item.isSpecial
                                  ? Colors.deepOrange
                                  : (isActive ? Colors.deepOrange : Colors.grey.shade600),
                            ),
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// Helper class untuk item navigasi
class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final bool isSpecial;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.index,
    this.isSpecial = false,
  });
}