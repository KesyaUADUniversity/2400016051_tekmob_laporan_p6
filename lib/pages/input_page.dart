import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../models/laporan.dart';
import '../services/db_helper.dart';
import '../services/theme_service.dart';
import '../pages/riwayat_page.dart';

class InputPage extends StatefulWidget {
  const InputPage({super.key});
  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _db = DbHelper();

  File? _foto;
  double? _lat, _lng;
  bool _isLoading = false;

  // Warna Neon
  final neonGreen = const Color(0xFF39FF14);
  final neonBlue = const Color(0xFF00D4FF);
  final neonOrange = const Color(0xFFFF9500);

  Future<void> _ambilFoto() async {
    final img = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
    if (img != null) setState(() => _foto = File(img.path));
  }

  Future<void> _ambilLokasi() async {
    setState(() => _isLoading = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw Exception('GPS tidak aktif');
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) 
        throw Exception('Izin lokasi ditolak');
      
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() { _lat = pos.latitude; _lng = pos.longitude; });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_foto == null || _lat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Foto dan Lokasi wajib diisi!'), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _db.insert(Laporan(
        judul: _judulCtrl.text, deskripsi: _deskripsiCtrl.text,
        latitude: _lat!, longitude: _lng!,
        fotoPath: _foto!.path, tanggal: DateTime.now().toIso8601String(),
      ));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RiwayatPage()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal simpan: $e'), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Colors.grey[800] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    // HAPUS SCAFFOLD DAN APPBAR - Langsung return body aja
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey, 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, 
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16), 
              decoration: BoxDecoration(
                color: cardColor, 
                borderRadius: BorderRadius.circular(12), 
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]
              ),
              child: TextFormField(
                controller: _judulCtrl,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  border: InputBorder.none, 
                  hintText: 'Judul Laporan',
                  hintStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.black54),
                  icon: Icon(Icons.title, color: textColor),
                ), 
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              )
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16), 
              decoration: BoxDecoration(
                color: cardColor, 
                borderRadius: BorderRadius.circular(12), 
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]
              ),
              child: TextFormField(
                controller: _deskripsiCtrl, 
                maxLines: 4,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  border: InputBorder.none, 
                  hintText: 'Deskripsi Kejadian',
                  hintStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.black54),
                  icon: Icon(Icons.description, color: textColor),
                ), 
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              )
            ),
            const SizedBox(height: 24),
            
            ElevatedButton.icon(
              onPressed: _ambilFoto, 
              icon: const Icon(Icons.camera_alt, color: Colors.black), 
              label: const Text('Ambil Foto', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: neonGreen, 
                padding: const EdgeInsets.symmetric(vertical: 14), 
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
              )
            ),
            const SizedBox(height: 12),
            if (_foto != null) ClipRRect(
              borderRadius: BorderRadius.circular(12), 
              child: Image.file(_foto!, height: 200, width: double.infinity, fit: BoxFit.cover)
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _ambilLokasi, 
              icon: const Icon(Icons.location_on, color: Colors.black), 
              label: Text(
                _lat != null 
                  ? 'Lat: ${_lat!.toStringAsFixed(4)}, Lng: ${_lng!.toStringAsFixed(4)}' 
                  : 'Dapatkan Lokasi GPS', 
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: neonOrange, 
                padding: const EdgeInsets.symmetric(vertical: 14), 
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
              )
            ),
            const SizedBox(height: 32),

            ElevatedButton.icon(
              onPressed: _isLoading ? null : _simpan, 
              icon: _isLoading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2)) 
                : const Icon(Icons.save, color: Colors.black),
              label: Text(
                _isLoading ? 'Menyimpan...' : 'Simpan Laporan', 
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: neonBlue, 
                padding: const EdgeInsets.symmetric(vertical: 16), 
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
              )
            ),
          ]
        )
      ),
    );
  }
}