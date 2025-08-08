import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/booking_model.dart';
import '../../../models/room_model.dart';
import '../../../services/booking_service.dart';
import '../../../services/room_service.dart';

class BuktiPendaftaranPage extends StatefulWidget {
  const BuktiPendaftaranPage({super.key});

  @override
  State<BuktiPendaftaranPage> createState() => _BuktiPendaftaranPageState();
}

class _BuktiPendaftaranPageState extends State<BuktiPendaftaranPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  List<Map<String, dynamic>>? _bookingsData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    _loadData();
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      if (!mounted) return;
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final data = await _loadConfirmedBookingsWithRooms();

      if (!mounted) return;
      setState(() {
        _bookingsData = data;
        _isLoading = false;
      });
      _animationController.forward(from: 0.0);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<List<Map<String, dynamic>>> _loadConfirmedBookingsWithRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    if (token == null) throw Exception("Token tidak ditemukan");

    final bookings = await BookingService.fetchMyBookings(token);
    final rooms = await RoomService.fetchRooms(token);

    final confirmed = bookings.where((b) => b.status?.toLowerCase() == "confirmed").toList();

    return confirmed.map((booking) {
      final matchedRoom = rooms.firstWhere(
        (room) => room.id == booking.roomId,
        orElse: () => RoomModel(
          id: -1,
          photo: '',
          roomPrice: 0,
          roomType: 'Unknown',
          isBooked: false,
        ),
      );

      return {"booking": booking, "room": matchedRoom};
    }).toList();
  }

  // ================== UI Widgets ==================

  Widget _buildEmptyState() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Belum Ada Pemesanan",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Belum ada pemesanan yang dikonfirmasi.\nSilakan lakukan pemesanan terlebih dahulu.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            // ElevatedButton.icon(
            //   onPressed: () => Navigator.of(context).pop(),
            //   icon: const Icon(Icons.add),
            //   label: const Text("Buat Pemesanan"),
            //   style: ElevatedButton.styleFrom(
            //     backgroundColor: Colors.deepOrange,
            //     foregroundColor: Colors.white,
            //     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            //     shape: RoundedRectangleBorder(
            //       borderRadius: BorderRadius.circular(8),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard(BookingModel booking, RoomModel room) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepOrange, Colors.orange],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.hotel, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.guestFullName ?? 'Nama tidak tersedia',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          room.roomType,
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "CONFIRMED",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildInfoItem(Icons.calendar_today, "Check-in", _formatDate(booking.checkIn))),
                      Container(width: 1, height: 40, color: Colors.grey[300]),
                      Expanded(child: _buildInfoItem(Icons.calendar_today_outlined, "Check-out", _formatDate(booking.checkOut))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildInfoItem(Icons.confirmation_number, "Booking ID", booking.bookingId?.toString() ?? '-')),
                      Container(width: 1, height: 40, color: Colors.grey[300]),
                      Expanded(child: _buildInfoItem(Icons.people, "Tamu", "${booking.totalGuest ?? '-'} orang")),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showDetailDialog(context, booking, room),
                      icon: const Icon(Icons.visibility, size: 18),
                      label: const Text("Lihat Detail"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.deepOrange,
                        side: BorderSide(color: Colors.deepOrange),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.deepOrange, size: 20),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  void _showDetailDialog(BuildContext context, BookingModel booking, RoomModel room) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
          child: Column(
            children: [
              _buildDialogHeader(booking),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailSection(
                        "Informasi Booking",
                        Icons.person,
                        [
                          _buildDetailItem("ID Booking", booking.bookingId?.toString() ?? '-'),
                          _buildDetailItem("Nama Tamu", booking.guestFullName ?? '-'),
                          _buildDetailItem("Email", booking.guestEmail ?? '-'),
                          _buildDetailItem("Jumlah Tamu", "${booking.totalGuest ?? '-'} orang"),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildDetailSection(
                        "Tanggal Menginap",
                        Icons.calendar_today,
                        [
                          _buildDetailItem("Check-in", _formatDate(booking.checkIn)),
                          _buildDetailItem("Check-out", _formatDate(booking.checkOut)),
                          _buildDetailItem("Durasi", _calculateDuration(booking.checkIn, booking.checkOut)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildDetailSection(
                        "Informasi Kamar",
                        Icons.hotel,
                        [
                          _buildDetailItem("Tipe Kamar", room.roomType),
                          _buildDetailItem("Harga per Malam", "Rp ${_formatCurrency(room.roomPrice)}"),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildConfirmationCodeSection(booking),
                    ],
                  ),
                ),
              ),
              _buildDialogActions(context),
            ],
          ),
        ),
      ),
    );
  }

Widget _buildDialogHeader(BookingModel booking) {
  final code = booking.confirmationCode?.trim() ?? '';
  final isVerified = booking.status?.toLowerCase() == 'confirmed' && code.length >= 4;

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [Colors.deepOrange, Colors.orange]),
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
    ),
    child: Row(
      children: [
        const Icon(Icons.receipt_long, color: Colors.white),
        const SizedBox(width: 12),
        const Text(
          "Riwayat",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        if (isVerified)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green[50],
              border: Border.all(color: Colors.green),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.green, size: 16),
                SizedBox(width: 6),
                Text(
                  "Terverifikasi",
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

  Widget _buildDetailSection(String title, IconData icon, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.deepOrange, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepOrange),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          const Text(": "),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationCodeSection(BookingModel booking) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Row(
            children: const [
              Icon(Icons.qr_code, color: Colors.deepOrange),
              SizedBox(width: 8),
              Text(
                "Kode Konfirmasi",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepOrange),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.deepOrange, width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking.confirmationCode ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      letterSpacing: 2,
                      color: Colors.deepOrange,
                      fontFamily: 'monospace',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                IconButton(
                  onPressed: () => _copyToClipboard(context, booking.confirmationCode ?? ''),
                  icon: const Icon(Icons.copy, color: Colors.deepOrange),
                  tooltip: "Salin kode",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text(
              "Tutup",
              style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: () => _showSnackBar(context, "Fitur download akan segera tersedia", Icons.info),
            icon: const Icon(Icons.download, size: 18),
            label: const Text("Download"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  // ================== Utility Functions ==================
  
  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      final months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      return "${date.day} ${months[date.month]} ${date.year}";
    } catch (e) {
      return dateStr;
    }
  }

  String _calculateDuration(String? checkIn, String? checkOut) {
    if (checkIn == null || checkOut == null) return '-';
    try {
      final start = DateTime.parse(checkIn);
      final end = DateTime.parse(checkOut);
      final duration = end.difference(start).inDays;
      return "$duration malam";
    } catch (e) {
      return '-';
    }
  }

  String _formatCurrency(num amount) {
    return amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    _showSnackBar(context, "Kode berhasil disalin", Icons.check_circle);
  }

  void _showSnackBar(BuildContext context, String message, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: Colors.deepOrange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // ================== Main Build Method ==================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Bukti Pendaftaran",
          style: TextStyle(color: Colors.white), // Membuat teks putih
        ),
        backgroundColor: Colors.deepOrange,
        iconTheme: const IconThemeData(color: Colors.white), // Untuk icon back/refresh
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: Colors.deepOrange,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
                        const SizedBox(height: 16),
                        const Text("Gagal memuat data"),
                        Text(_error!),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadData,
                          icon: const Icon(Icons.refresh),
                          label: const Text("Coba Lagi"),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                        )
                      ],
                    ),
                  )
                : _bookingsData == null || _bookingsData!.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _bookingsData!.length,
                        itemBuilder: (context, index) {
                          final booking = _bookingsData![index]["booking"] as BookingModel;
                          final room = _bookingsData![index]["room"] as RoomModel;
                          return _buildBookingCard(booking, room);
                        },
                      ),
      ),
    );
  }
}