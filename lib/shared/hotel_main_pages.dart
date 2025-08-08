import 'package:flutter/material.dart';
import '../models/room_model.dart';
import '../models/booking_model.dart';
import '../services/room_service.dart';
import '../services/booking_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Admin Pages
import 'adminpages/home_admin_page.dart';
import 'adminpages/room_konten_page.dart';
import 'adminpages/tambah_konten_page.dart';
import 'adminpages/data_booking_page.dart';
import 'adminpages/profil_admin_page.dart';

// User Pages
import 'userpages/beranda_page.dart';
import 'userpages/booking_page.dart';
import 'userpages/pemesanan_page.dart';
import 'userpages/profil_user_page.dart';

class HotelMainPages extends StatefulWidget {
  final int index;
  final bool isAdmin;

  const HotelMainPages({
    super.key,
    required this.index,
    required this.isAdmin,
  });

  @override
  State<HotelMainPages> createState() => HotelMainPagesState();
}

class HotelMainPagesState extends State<HotelMainPages> {
  Future<List<RoomModel>>? _rooms;
  Future<List<BookingModel>>? _bookings;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    if (token != null) {
      setState(() {
        _rooms = RoomService.fetchRooms(token);
        _bookings = BookingService.fetchAllBookings(token); // untuk admin
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_rooms == null || (_bookings == null && widget.isAdmin)) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (widget.isAdmin) {
      switch (widget.index) {
        case 0:
          return FutureBuilder<List<dynamic>>(
            future: Future.wait([_rooms!, _bookings!]),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
              }

              final rooms = snapshot.data![0] as List<RoomModel>;
              final bookings = snapshot.data![1] as List<BookingModel>;

              return HomeAdminPage(
                rooms: rooms,
                bookings: bookings,
              );
            },
          );
        case 1:
          return RoomKontenPage(roomsFuture: _rooms!);
        case 2:
          return const TambahKontenPage();
        case 3:
          return const DataBookingPage();
        case 4:
          return const ProfilAdminPage();
      }
    } else {
      switch (widget.index) {
        case 0:
          return BerandaPage(roomsFuture: _rooms!);
        case 1:
          return BookingPage(roomsFuture: _rooms!);
        case 2:
          return PemesananPage();
        case 3:
          return const ProfilUserPage();
      }
    }

    return const Center(child: Text('Halaman tidak ditemukan'));
  }
}
