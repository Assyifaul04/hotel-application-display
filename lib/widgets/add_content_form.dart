import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:aplikasi_hotel/services/room_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/room_model.dart';

class AddContentForm extends StatefulWidget {
  final RoomModel? roomData; // Optional parameter untuk edit mode
  
  const AddContentForm({super.key, this.roomData});
  
  @override
  State<AddContentForm> createState() => _AddContentFormState();
}

class _AddContentFormState extends State<AddContentForm> {
  final _formKey = GlobalKey<FormState>();
  final _roomTypeController = TextEditingController();
  final _roomPriceController = TextEditingController();
  File? _selectedImage;
  bool isLoading = false;
  bool get isEditMode => widget.roomData != null;

  @override
  void initState() {
    super.initState();
    // Jika mode edit, populate form dengan data existing
    if (isEditMode) {
      _roomTypeController.text = widget.roomData!.roomType;
      _roomPriceController.text = widget.roomData!.roomPrice.toString();
      // Note: untuk edit, gambar akan tetap menggunakan yang lama jika tidak diubah
    }
  }

  @override
  void dispose() {
    _roomTypeController.dispose();
    _roomPriceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxHeight: 1000,
        maxWidth: 1000,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() => _selectedImage = File(picked.path));
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Gagal memilih gambar: $e', Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                color == Colors.green ? Icons.check_circle : Icons.error,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  void _submit() async {
    // Validasi form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validasi gambar untuk mode tambah
    if (!isEditMode && _selectedImage == null) {
      _showSnackBar('Gambar belum dipilih', Colors.orange);
      return;
    }

    setState(() => isLoading = true);

    try {
      // Ambil token dari shared_preferences
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      bool success;
      
      if (isEditMode) {
        // Mode edit - update room
        success = await RoomService.updateRoom(
          roomId: widget.roomData!.id,
          roomType: _roomTypeController.text.trim(),
          roomPrice: double.parse(_roomPriceController.text.trim()),
          imageFile: _selectedImage, // null jika tidak mengubah gambar
          token: token,
        );
      } else {
        // Mode tambah - create room
        success = await RoomService.createRoom(
          roomType: _roomTypeController.text.trim(),
          roomPrice: double.parse(_roomPriceController.text.trim()),
          imageFile: _selectedImage!,
          token: token,
        );
      }

      if (mounted) {
        setState(() => isLoading = false);

        if (success) {
          Navigator.pop(context, true);
          _showSnackBar(
            isEditMode 
                ? 'Kamar berhasil diperbarui!' 
                : 'Kamar berhasil ditambahkan!',
            Colors.green,
          );
        } else {
          _showSnackBar(
            isEditMode 
                ? 'Gagal memperbarui kamar!' 
                : 'Gagal menambahkan kamar!',
            Colors.red,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        _showSnackBar('Terjadi kesalahan: $e', Colors.red);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Kamar' : 'Tambah Kamar'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.deepOrange, Colors.orangeAccent],
            ),
          ),
        ),
      ),
      backgroundColor: Colors.grey[50],
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.deepOrange.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.hotel,
                      color: Colors.deepOrange,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditMode ? 'Edit Kamar' : 'Tambah Kamar Baru',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        isEditMode 
                            ? 'Perbarui informasi kamar'
                            : 'Isi informasi kamar hotel',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              // Form
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Room Type Field
                        const Text(
                          'Tipe Kamar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _roomTypeController,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            hintText: 'Masukkan tipe kamar (contoh: Deluxe)',
                            prefixIcon: const Icon(Icons.bed, color: Colors.deepOrange),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.deepOrange, width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red, width: 1),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            counterText: '',
                          ),
                          maxLength: 50,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Tipe kamar wajib diisi';
                            }
                            if (value.trim().length < 3) {
                              return 'Tipe kamar minimal 3 karakter';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Room Price Field
                        const Text(
                          'Harga per Malam',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _roomPriceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            hintText: 'Masukkan harga dalam rupiah',
                            prefixIcon: const Icon(Icons.attach_money, color: Colors.deepOrange),
                            prefixText: 'Rp ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.deepOrange, width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red, width: 1),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Harga wajib diisi';
                            }
                            final price = double.tryParse(value.trim());
                            if (price == null) {
                              return 'Harga harus berupa angka';
                            }
                            if (price <= 0) {
                              return 'Harga harus lebih besar dari 0';
                            }
                            if (price > 10000000) {
                              return 'Harga terlalu besar';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Image Section
                        const Text(
                          'Foto Kamar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _selectedImage != null 
                                  ? Colors.deepOrange 
                                  : Colors.grey.shade300,
                              width: 2,
                              style: BorderStyle.solid,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            color: _selectedImage != null 
                                ? Colors.deepOrange.shade50 
                                : Colors.grey.shade50,
                          ),
                          child: Column(
                            children: [
                              if (_selectedImage != null) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    _selectedImage!,
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Foto berhasil dipilih',
                                  style: TextStyle(
                                    color: Colors.deepOrange,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ] else if (isEditMode) ...[
                                const Icon(
                                  Icons.photo,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Menggunakan foto lama\n(pilih foto baru untuk mengubah)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                ),
                              ] else ...[
                                Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 48,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Belum ada foto dipilih',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: isLoading ? null : _pickImage,
                                icon: const Icon(Icons.photo_library),
                                label: Text(
                                  _selectedImage != null || isEditMode
                                      ? 'Ubah Foto' 
                                      : 'Pilih Foto'
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepOrange,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: isLoading
                                ? const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        'Menyimpan...',
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(isEditMode ? Icons.update : Icons.save),
                                      const SizedBox(width: 8),
                                      Text(
                                        isEditMode ? 'Perbarui Kamar' : 'Simpan Kamar',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}