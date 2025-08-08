import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/booking_model.dart';
import '../../../services/booking_service.dart';

class PemesananPage extends StatefulWidget {
  final Function(int)? onTabChange;
  const PemesananPage({super.key, this.onTabChange});

  @override
  State<PemesananPage> createState() => _PemesananPageState();
}

class _PemesananPageState extends State<PemesananPage>
    with SingleTickerProviderStateMixin {
  Future<List<BookingModel>> _futureBookings = Future.value([]);
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _loadBookings();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    if (!mounted) return;
    if (token != null) {
      setState(() {
        _futureBookings = BookingService.fetchMyBookings(token).then((all) {
          return all.where((b) => b.status?.toLowerCase() != "confirmed").toList();
        });
      });
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: FutureBuilder<List<BookingModel>>(
        future: _futureBookings,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          } else if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }
          final bookings = snapshot.data!;
          return FadeTransition(
            opacity: _fadeAnimation,
            child: RefreshIndicator(
              onRefresh: () async => _loadBookings(),
              color: Colors.deepOrange,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: bookings.length,
                itemBuilder: (context, index) {
                  final booking = bookings[index];
                  return TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 300 + (index * 100)),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, 50 * (1 - value)),
                        child: Opacity(
                          opacity: value,
                          child: _buildBookingCard(booking, index),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

    PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      title: const Text(
        "Pemesanan Saya",
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: Colors.white,
        ),
      ),
      backgroundColor: Colors.deepOrange,
      centerTitle: true,
      elevation: 0,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepOrange, Colors.deepOrange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Colors.deepOrange,
            strokeWidth: 3,
          ),
          SizedBox(height: 16),
          Text(
            "Memuat pemesanan...",
            style: TextStyle(
              color: Colors.grey,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.redAccent,
          ),
          const SizedBox(height: 16),
          const Text(
            "Terjadi Kesalahan",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadBookings,
            icon: const Icon(Icons.refresh),
            label: const Text("Coba Lagi"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hotel_outlined,
            size: 100,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 24),
          const Text(
            "Belum Ada Pemesanan",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Anda belum memiliki pemesanan kamar.\nMulai pesan kamar impian Anda!",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildBookingCard(BookingModel booking, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
       child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              _buildCardHeader(booking),
              _buildCardBody(booking),
            ],
          ),
        ),
      ),
    );
  }
Widget _buildCardHeader(BookingModel booking) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [Colors.deepOrange.shade600, Colors.deepOrange.shade600],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.hotel,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking.roomType ?? "Tipe Kamar Tidak Tersedia",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "ID: ${booking.bookingId ?? '-'}",
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        if ((booking.status?.toLowerCase() ?? "") != "confirmed")
  PopupMenuButton<String>(
    icon: const Icon(Icons.more_vert, color: Colors.white),
    onSelected: (value) {
      if (value == 'detail') {
        _showDetailDialog(context, booking);
      } else if (value == 'hapus') {
        _showDeleteDialog(context, booking); // fungsi ini akan kita buat di bawah
      }
    },
    itemBuilder: (context) {
      final status = booking.status?.toLowerCase() ?? '';
      if (status == 'cancelled') {
        return [
          const PopupMenuItem(
            value: 'detail',
            child: Text('Lihat Detail'),
          ),
          const PopupMenuItem(
            value: 'hapus',
            child: Text('Hapus'),
          ),
        ];
      } else {
        return [
          const PopupMenuItem(
            value: 'detail',
            child: Text('Lihat Detail'),
          ),
        ];
      }
    },
  ),

      ],
    ),
  );
}

  Widget _buildCardBody(BookingModel booking) {
  final status = booking.status?.toLowerCase() ?? "";
  bool showCancelButton = status == "pending";

  return Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        _buildDateRow(
          icon: Icons.login,
          label: "Check-in",
          date: booking.checkIn ?? '-',
          color: Colors.green,
          trailing: _buildStatusBadge(booking.status ?? "Pending"),
        ),
        const SizedBox(height: 12),
        _buildDateRow(
          icon: Icons.logout,
          label: "Check-out",
          date: booking.checkOut ?? '-',
          color: Colors.red,
        ),
        const SizedBox(height: 16),
        if (showCancelButton)
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showCancelDialog(context, booking),
                  icon: const Icon(Icons.cancel_outlined, size: 18),
                  label: const Text("Batalkan"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          )
        else
          _buildStatusMessage(status),
      ],
    ),
  );
}


  Widget _buildDateRow({
  required IconData icon,
  required String label,
  required String date,
  required Color color,
  Widget? trailing,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              date,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
      if (trailing != null) ...[
        const SizedBox(width: 8),
        trailing,
      ]
    ],
  );
}


  Widget _buildStatusBadge(String status) {
    Color color;
    Color backgroundColor;
    switch (status.toLowerCase()) {
      case "pending":
        color = Colors.orange.shade700;
        backgroundColor = Colors.orange.shade50;
        break;
      case "confirmed":
        color = Colors.green.shade700;
        backgroundColor = Colors.green.shade50;
        break;
      case "cancelled":
        color = Colors.red.shade700;
        backgroundColor = Colors.red.shade50;
        break;
      default:
        color = Colors.grey.shade700;
        backgroundColor = Colors.grey.shade50;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  void _showDetailDialog(BuildContext context, BookingModel booking) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Detail Pemesanan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDetailRow("ID Booking", booking.bookingId?.toString() ?? '-'),
            _buildDetailRow("Tipe Kamar", booking.roomType ?? '-'),
            _buildDetailRow("Check-in", booking.checkIn ?? '-'),
            _buildDetailRow("Check-out", booking.checkOut ?? '-'),
            const SizedBox(height: 16),
            _buildStatusMessage(booking.status?.toLowerCase() ?? ""),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          const Text(": "),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusMessage(String status) {
    String message;
    Color bgColor;

  if (status == "confirmed") {
    message = "Pemesanan Anda telah berhasil dikonfirmasi. Terima kasih atas kepercayaannya.";
    bgColor = Colors.green.shade50;
    } else if (status == "cancelled") {
      message = "Pemesanan ini telah dibatalkan. Semoga kami bisa melayani Anda di kesempatan berikutnya.";
      bgColor = Colors.red.shade50;
    } else {
      message = "Belum ada tindakan yang dapat dilakukan untuk pemesanan ini saat ini.";
      bgColor = Colors.grey.shade300;
    }


    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            status == "confirmed"
                ? Icons.check_circle_outline
                : status == "cancelled"
                    ? Icons.cancel_outlined
                    : Icons.info_outline,
            color: status == "confirmed"
                ? Colors.green
                : status == "cancelled"
                    ? Colors.red
                    : Colors.grey,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: status == "confirmed"
                    ? Colors.green.shade900
                    : status == "cancelled"
                        ? Colors.red.shade900
                        : Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context, BookingModel booking) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Batalkan Pemesanan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              "Yakin ingin membatalkan pemesanan kamar '${booking.roomType ?? 'Tidak diketahui'}' "
              "dengan check-in pada ${booking.checkIn ?? '-'}?",
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Tindakan ini tidak dapat dibatalkan!",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Navigator.pop(dialogContext);
              final prefs = await SharedPreferences.getInstance();
              final token = prefs.getString("token");
              if (!mounted) return;
              if (token == null || booking.bookingId == null) {
                _showSnackBar("Data tidak lengkap", isError: true);
                return;
              }
              try {
                await BookingService.cancelBooking(booking.bookingId!, token);
                if (mounted) {
                  _showSnackBar("Pemesanan berhasil dibatalkan");
                  _loadBookings();
                }
              } catch (e) {
                if (mounted) {
                  _showSnackBar("Gagal membatalkan: $e", isError: true);
                }
              }
            },
            child: const Text("Batalkan"),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, BookingModel booking) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text("Hapus Pemesanan"),
      content: const Text("Apakah Anda yakin ingin menghapus data pemesanan ini?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString("token");
            if (token == null || booking.bookingId == null) {
              _showSnackBar("Data tidak lengkap", isError: true);
              return;
            }
            try {
              await BookingService.deleteBooking(booking.bookingId!, token); // Pastikan fungsi ini tersedia di BookingService
              if (mounted) {
                _showSnackBar("Pemesanan berhasil dihapus");
                _loadBookings();
              }
            } catch (e) {
              if (mounted) {
                _showSnackBar("Gagal menghapus: $e", isError: true);
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text("Hapus"),
        ),
      ],
    ),
  );
}


  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}