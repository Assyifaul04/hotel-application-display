import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/hotel_main_pages.dart';
import '../../widgets/add_content_form.dart';
import '../../widgets/bottom_nav_bar.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  bool isAdmin = false;
  bool isGuest = false;

  final GlobalKey<HotelMainPagesState> _hotelMainKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadUserState();
  }

  Future<void> _loadUserState() async {
    final stopwatch = Stopwatch()..start();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    final role = prefs.getString("role");
    final guest = prefs.getBool("isGuest") ?? false;

    print('DASHBOARD: token=$token, role=$role, isGuest=$guest');

    setState(() {
      isGuest = guest || (token == null || role == null);
      isAdmin = role == 'ROLE_ADMIN';
    });

    print('⏱️ _loadUserState completed in ${stopwatch.elapsedMilliseconds} ms');
  }

  void _handleItemTap(int index) {
    if (isGuest && index != 0) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    if (index == 2 && isAdmin) {
      _showAddContentBottomSheet();
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  void _showAddContentBottomSheet() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const AddContentForm(),
    );

    if (result == true) {
      setState(() {
        _selectedIndex = 1;
      });

      await Future.delayed(const Duration(milliseconds: 300));
      _hotelMainKey.currentState?.loadData(); // ✅ diperbaiki dari loadRooms() ke loadData()
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HotelMainPages(
        key: _hotelMainKey,
        index: _selectedIndex,
        isAdmin: isAdmin,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _handleItemTap,
        isAdmin: isAdmin,
        isGuest: isGuest,
      ),
    );
  }
}
