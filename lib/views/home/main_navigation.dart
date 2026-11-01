import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/views/events/events_screen.dart';
import 'package:ubsi_sport/views/history/my_bookings_screen.dart';
import 'package:ubsi_sport/views/home/home_screen.dart';
import 'package:ubsi_sport/views/profile/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  final ProfileModel profile;
  final int initialIndex;

  const MainNavigation({
    super.key,
    required this.profile,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 3);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        profile: widget.profile,
        onProfileTap: () => setState(() => _currentIndex = 3),
      ),
      MyBookingsScreen(profile: widget.profile),
      const EventsScreen(),
      ProfileScreen(profile: widget.profile),
    ];

    return Scaffold(
      extendBody: true,
      body: screens[_currentIndex],
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.10),
                borderRadius: BorderRadius.circular(34),
                border: Border.all(
                  color: const Color(0xFF94A3B8).withOpacity(0.35),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(0, Icons.home_rounded, 'Beranda'),
                  _buildNavItem(1, Icons.receipt_long_rounded, 'Pesanan'),
                  // Center Floating Sport Button (like in mockup)
                  GestureDetector(
                    onTap: () {
                      setState(() => _currentIndex = 0);
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF0072FF), Color(0xFF00C6FF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x660072FF),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.sports_soccer_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  _buildNavItem(2, Icons.emoji_events_rounded, 'Turnamen'),
                  _buildNavItem(3, Icons.person_rounded, 'Akun'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 24,
            color: isSelected
                ? const Color(0xFF0D6EFD)
                : const Color(0xFF94A3B8),
          ),
          const SizedBox(height: 2),
          if (isSelected)
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF0D6EFD),
              ),
            ),
        ],
      ),
    );
  }
}
