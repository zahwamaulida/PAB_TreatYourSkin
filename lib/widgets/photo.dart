import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Ambil foto dari kamera/galeri, diperkecil lalu diubah ke teks (base64)
/// supaya bisa disimpan di Firestore. Null jika batal atau gagal.
Future<String?> pickPhoto(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Kamera'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Galeri'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;

  String? error;
  try {
    final file = await ImagePicker()
        .pickImage(source: source, maxWidth: 480, maxHeight: 480, imageQuality: 60);
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length <= 300 * 1024) return base64Encode(bytes);
    error = 'Ukuran foto terlalu besar, pilih foto lain.';
  } catch (e) {
    error = 'Gagal mengambil foto.';
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }
  return null;
}

Widget photoImage(String data, double size) => ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.memory(base64Decode(data),
          width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true),
    );
