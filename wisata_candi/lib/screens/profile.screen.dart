import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _imageKey = 'profile_image_path';

  final ImagePicker _picker = ImagePicker();
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  // Memuat path gambar yang tersimpan
  Future<void> _loadImage() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_imageKey);
    if (!mounted) return;
    if (path != null && File(path).existsSync()) {
      setState(() => _imagePath = path);
    }
  }

  // Mengambil gambar lalu menyimpan path-nya
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );

      if (pickedFile == null) return; // pengguna membatalkan

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_imageKey, pickedFile.path);

      if (!mounted) return;
      setState(() => _imagePath = pickedFile.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil gambar: $e')),
      );
    }
  }

  // Menampilkan pilihan sumber gambar
  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Kamera'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Center(
        child: GestureDetector(
          onTap: _showPicker,
          child: CircleAvatar(
            radius: 60,
            backgroundImage:
                _imagePath != null ? FileImage(File(_imagePath!)) : null,
            child: _imagePath == null
                ? const Icon(Icons.camera_alt, size: 40)
                : null,
          ),
        ),
      ),
    );
  }
}