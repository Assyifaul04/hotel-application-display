import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../models/room_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/booking_service.dart';

class RoomDetailPage extends StatelessWidget {
  final RoomModel room;
  const RoomDetailPage({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final photoBytes = base64Decode(room.photo.split(',').last);
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar dengan gambar hero
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(
                    photoBytes,
                    fit: BoxFit.cover,
                  ),
                  // Gradient overlay
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.3),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            backgroundColor: Colors.deepOrange,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.favorite_border, color: Colors.black87),
                  onPressed: () {},
                ),
              ),
            ],
          ),
          
          // Content
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Info
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                room.roomType,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.star, color: Colors.amber[600], size: 20),
                                  const SizedBox(width: 4),
                                  const Text(
                                    "4.8 (124 reviews)",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.deepOrange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "Rp${room.roomPrice.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepOrange,
                                ),
                              ),
                              const Text(
                                "per malam",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Fasilitas
                    const Text(
                      "Fasilitas",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        _buildFacilityItem(Icons.ac_unit, "AC"),
                        _buildFacilityItem(Icons.tv, "TV"),
                        _buildFacilityItem(Icons.wifi, "WiFi"),
                        _buildFacilityItem(Icons.bathtub, "Kamar Mandi"),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Deskripsi
                    const Text(
                      "Tentang Kamar",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: const Text(
                        "Kamar dilengkapi dengan fasilitas lengkap seperti AC, TV, WiFi, dan kamar mandi pribadi. Nikmati kenyamanan seperti di rumah dengan pelayanan terbaik dari kami. Tersedia juga room service 24 jam untuk kenyamanan Anda.",
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Lokasi
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.deepOrange),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            "Jl. Pemuda No. 123, Surabaya",
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text("Lihat Peta"),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Booking Button
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.deepOrange, Colors.orange],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepOrange.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          _showBookingDialog(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.book_online, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              "Booking Sekarang",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Contact Button
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.deepOrange),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.phone, color: Colors.deepOrange),
                          SizedBox(width: 8),
                          Text(
                            "Hubungi Kami",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.deepOrange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFacilityItem(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.deepOrange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.deepOrange, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
  required TextEditingController controller,
  required String label,
  required IconData icon,
  TextInputType keyboardType = TextInputType.text,
  String? Function(String?)? validator,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}

Widget _buildDateField({
  required BuildContext context,
  required TextEditingController controller,
  required String label,
  required IconData icon,
  required DateTime firstDate,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      readOnly: true,
      onTap: () async {
        FocusScope.of(context).unfocus();
        final picked = await showDatePicker(
          context: context,
          initialDate: firstDate,
          firstDate: firstDate,
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          controller.text = picked.toIso8601String().split("T")[0];
        }
      },
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}

  
void _showBookingDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController checkInController = TextEditingController();
    final TextEditingController checkOutController = TextEditingController();
    final TextEditingController adultsController = TextEditingController();
    final TextEditingController childrenController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Form(
  key: _formKey,
  child: SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            "Formulir Pemesanan",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.deepOrange,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Nama
        _buildTextField(
          controller: nameController,
          label: "Nama Lengkap",
          icon: Icons.person,
          validator: (v) => v!.isEmpty ? "Nama lengkap wajib diisi" : null,
        ),

        // Email
        _buildTextField(
          controller: emailController,
          label: "Email",
          icon: Icons.email,
          validator: (v) => v!.isEmpty ? "Email wajib diisi" : null,
        ),

        // Check-In
        _buildDateField(
          context: context,
          controller: checkInController,
          label: "Tanggal Check-In",
          icon: Icons.calendar_today,
          firstDate: DateTime.now(),
        ),

        // Check-Out
        _buildDateField(
          context: context,
          controller: checkOutController,
          label: "Tanggal Check-Out",
          icon: Icons.calendar_today_outlined,
          firstDate: DateTime.now().add(const Duration(days: 1)),
        ),

        // Jumlah Dewasa
        _buildTextField(
          controller: adultsController,
          label: "Jumlah Dewasa",
          icon: Icons.people,
          keyboardType: TextInputType.number,
          validator: (v) => v!.isEmpty ? "Jumlah dewasa wajib diisi" : null,
        ),

        // Jumlah Anak
        _buildTextField(
          controller: childrenController,
          label: "Jumlah Anak",
          icon: Icons.child_friendly,
          keyboardType: TextInputType.number,
          validator: (v) => v!.isEmpty ? "Jumlah anak wajib diisi" : null,
        ),

        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                final prefs = await SharedPreferences.getInstance();
                final token = prefs.getString("token");

                if (token == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Token tidak ditemukan. Silakan login ulang.")),
                  );
                  return;
                }

                final data = {
                  "guestFullName": nameController.text,
                  "guestEmail": emailController.text,
                  "checkIn": checkInController.text,
                  "checkOut": checkOutController.text,
                  "adults": int.tryParse(adultsController.text) ?? 0,
                  "children": int.tryParse(childrenController.text) ?? 0,
                  "totalGuest": (int.tryParse(adultsController.text) ?? 0) +
                                (int.tryParse(childrenController.text) ?? 0),
                  "confirmationCode": "KODE-${DateTime.now().millisecondsSinceEpoch}",
                  "roomId": room.id,
                };

                try {
                  await BookingService.createBooking(data, token);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Pemesanan berhasil dikirim!")),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Gagal booking: $e")),
                  );
                }
              }
            },
            icon: const Icon(Icons.check),
            label: const Text("Konfirmasi Pemesanan"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    ),
  ),
),

        ),
      ),
    );
  }
}