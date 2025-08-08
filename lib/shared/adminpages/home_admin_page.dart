import 'package:flutter/material.dart';
import 'dart:math';

// Import your existing models instead of defining them here
import 'package:aplikasi_hotel/models/room_model.dart';
import 'package:aplikasi_hotel/models/booking_model.dart';

class HomeAdminPage extends StatefulWidget {
  final List<BookingModel>? bookings;
  final List<RoomModel>? rooms;

  const HomeAdminPage({
    super.key,
    this.bookings,
    this.rooms,
  });

  @override
  State<HomeAdminPage> createState() => _HomeAdminPageState();
}

class _HomeAdminPageState extends State<HomeAdminPage> {
  late List<BookingModel> bookings;
  late List<RoomModel> rooms;

  @override
  void initState() {
    super.initState();
    // Initialize with sample data if none provided
    bookings = widget.bookings ?? _getSampleBookings();
    rooms = widget.rooms ?? _getSampleRooms();
  }

  // Sample data for demo purposes
  List<BookingModel> _getSampleBookings() {
    return [
      BookingModel(bookingId: 1, status: 'confirmed', checkIn: '2024-12-01', checkOut: '2024-12-03', roomType: 'Standard', totalGuest: 2),
      BookingModel(bookingId: 2, status: 'confirmed', checkIn: '2024-12-02', checkOut: '2024-12-05', roomType: 'Deluxe', totalGuest: 3),
      BookingModel(bookingId: 3, status: 'confirmed', checkIn: '2024-12-03', checkOut: '2024-12-06', roomType: 'Suite', totalGuest: 4),
      BookingModel(bookingId: 4, status: 'confirmed', checkIn: '2024-12-04', checkOut: '2024-12-07', roomType: 'Standard', totalGuest: 2),
      BookingModel(bookingId: 5, status: 'confirmed', checkIn: '2024-12-05', checkOut: '2024-12-08', roomType: 'Presidential', totalGuest: 2),
      BookingModel(bookingId: 6, status: 'confirmed', checkIn: '2024-11-28', checkOut: '2024-11-30', roomType: 'Deluxe', totalGuest: 2),
      BookingModel(bookingId: 7, status: 'confirmed', checkIn: '2024-11-25', checkOut: '2024-11-27', roomType: 'Standard', totalGuest: 3),
    ];
  }

  List<RoomModel> _getSampleRooms() {
    return [
      RoomModel(id: 1, photo: '', roomPrice: 500000, roomType: 'Standard', isBooked: true),
      RoomModel(id: 2, photo: '', roomPrice: 500000, roomType: 'Standard', isBooked: false),
      RoomModel(id: 3, photo: '', roomPrice: 750000, roomType: 'Deluxe', isBooked: true),
      RoomModel(id: 4, photo: '', roomPrice: 750000, roomType: 'Deluxe', isBooked: false),
      RoomModel(id: 5, photo: '', roomPrice: 1200000, roomType: 'Suite', isBooked: true),
      RoomModel(id: 6, photo: '', roomPrice: 2500000, roomType: 'Presidential', isBooked: false),
    ];
  }

  // Analytics calculations
  int get totalRooms => rooms.length;
  int get occupiedRooms => rooms.where((room) => room.isBooked).length;
  double get occupancyRate => totalRooms > 0 ? (occupiedRooms / totalRooms) * 100 : 0;
  
  List<BookingModel> get confirmedBookings =>
    bookings.where((booking) => booking.status == 'confirmed').toList();

  List<double> get weeklyOccupancy {
    // Generate sample weekly data based on current occupancy
    List<double> weekly = [];
    final baseRate = occupancyRate;
    final random = Random();
    
    for (int i = 0; i < 7; i++) {
      final variance = random.nextDouble() * 20 - 10; // ±10% variance
      weekly.add((baseRate + variance).clamp(0, 100));
    }
    return weekly;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildGradientAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 20),
              _buildStatsCards(),
              const SizedBox(height: 24),
              _buildOccupancyChart(),
              const SizedBox(height: 24),
              _buildRecentBookings(),
              const SizedBox(height: 24),
              _buildQuickActions(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildGradientAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepOrange, Colors.orangeAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      title: const Text(
        'Dashboard Admin',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
      centerTitle: true,
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.deepOrange, Colors.orangeAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.deepOrange.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Selamat Datang",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Hotel Kita",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Hari ini: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.hotel,
                  size: 32,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            "Total Kamar",
            totalRooms.toString(),
            Icons.hotel_outlined,
            const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF9C88FF)]),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            "Kamar Terisi",
            occupiedRooms.toString(),
            Icons.check_circle_outline,
            const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00E676)]),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            "Okupansi",
            "${occupancyRate.toStringAsFixed(1)}%",
            Icons.trending_up,
            const LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)]),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, LinearGradient gradient) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOccupancyChart() {
    final List<String> days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final weeklyData = weeklyOccupancy;
    final averageOccupancy = weeklyData.reduce((a, b) => a + b) / weeklyData.length;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Tingkat Okupansi (7 Hari)",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00D4AA), Color(0xFF00E676)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Rata-rata: ${averageOccupancy.toStringAsFixed(1)}%",
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: CustomPaint(
              size: const Size(double.infinity, 200),
              painter: EnhancedLineChartPainter(weeklyData, days),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentBookings() {
    final recentBookings = confirmedBookings.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Booking Terbaru",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Total: ${confirmedBookings.length}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...recentBookings.map((booking) => Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF00D4AA), Color(0xFF00E676)],
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.guestFullName ?? 'Guest ${booking.bookingId}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${booking.roomType} • ${booking.checkIn} - ${booking.checkOut}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00D4AA), Color(0xFF00E676)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        booking.status?.toUpperCase() ?? 'CONFIRMED',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {"label": "Check-in", "icon": Icons.login, "gradient": const LinearGradient(colors: [Color(0xFF00D4AA), Color(0xFF00E676)])},
      {"label": "Check-out", "icon": Icons.logout, "gradient": const LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)])},
      {"label": "Laporan", "icon": Icons.assessment, "gradient": const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF9C88FF)])},
      {"label": "Setting", "icon": Icons.settings, "gradient": const LinearGradient(colors: [Color(0xFFFFB74D), Color(0xFFFFCC80)])},
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Aksi Cepat",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: actions.map((action) => _buildActionButton(
              action["label"] as String,
              action["icon"] as IconData,
              action["gradient"] as LinearGradient,
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, LinearGradient gradient) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

class EnhancedLineChartPainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;

  EnhancedLineChartPainter(this.data, this.labels);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = Colors.deepOrange
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.deepOrange.withOpacity(0.3),
          Colors.deepOrange.withOpacity(0.05),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.15)
      ..strokeWidth = 1;

    // Draw grid lines
    for (int i = 0; i <= 4; i++) {
      final y = size.height * 0.8 * i / 4;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    final maxValue = data.reduce((a, b) => a > b ? a : b);
    final minValue = data.reduce((a, b) => a < b ? a : b);
    final range = maxValue - minValue;

    if (range == 0) return;

    final path = Path();
    final fillPath = Path();
    
    fillPath.moveTo(0, size.height * 0.8);

    for (int i = 0; i < data.length; i++) {
      final x = (size.width / (data.length - 1)) * i;
      final y = size.height * 0.8 - ((data[i] - minValue) / range) * size.height * 0.7;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      // Draw enhanced dots with shadow
      canvas.drawCircle(
        Offset(x, y + 2),
        6,
        Paint()..color = Colors.black.withOpacity(0.1),
      );
      canvas.drawCircle(
        Offset(x, y),
        6,
        Paint()..color = Colors.deepOrange,
      );
      canvas.drawCircle(
        Offset(x, y),
        3,
        Paint()..color = Colors.white,
      );

      // Draw labels
      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, size.height * 0.85),
      );
    }

    fillPath.lineTo(size.width, size.height * 0.8);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}