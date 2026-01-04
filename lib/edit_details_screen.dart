import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class EditDetailsScreen extends StatefulWidget {
  final String hallId;
  const EditDetailsScreen({super.key, required this.hallId});

  @override
  State<EditDetailsScreen> createState() => _EditDetailsScreenState();
}

class _EditDetailsScreenState extends State<EditDetailsScreen> {
  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _amenitiesController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String hallName = '';
  String? existingImageUrl;
  File? _selectedImage;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadHallData();
  }

  Future<void> _loadHallData() async {
    final doc = await FirebaseFirestore.instance.collection('halls').doc(widget.hallId).get();
    if (doc.exists) {
      final data = doc.data()!;
      final images = data['images'] is List ? List<String>.from(data['images']) : [];
      setState(() {
        hallName = data['name'] ?? '';
        _capacityController.text = (data['capacity'] ?? '').toString();
        _priceController.text = (data['price'] ?? '').toString();
        _amenitiesController.text = data['amenities'] is List ? (data['amenities'] as List).join(', ') : (data['amenities'] ?? '');
        _descriptionController.text = data['description'] ?? '';
        existingImageUrl = images.isNotEmpty ? images[0] : null;
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  Future<String?> _uploadImage() async {
    if (_selectedImage == null) return existingImageUrl;
    try {
      final fileName = 'halls/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance.ref().child(fileName);
      await ref.putFile(_selectedImage!);
      return await ref.getDownloadURL();
    } catch (e) {
      print('Error uploading image: $e');
      return existingImageUrl;
    }
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);
    try {
      String? imageUrl = await _uploadImage();
      await FirebaseFirestore.instance.collection('halls').doc(widget.hallId).update({
        'capacity': int.tryParse(_capacityController.text) ?? 0,
        'price': double.tryParse(_priceController.text) ?? 0,
        'amenities': _amenitiesController.text.split(',').map((e) => e.trim()).toList(),
        'description': _descriptionController.text,
        'images': imageUrl != null ? [imageUrl] : [],
      });
      _showEditSuccessPopup();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _showEditSuccessPopup() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Hall Edited", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            const Text("Your Hall has been edited successfully.", textAlign: TextAlign.center),
            const SizedBox(height: 20),
            SizedBox(
              width: 100,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF1B4C4)),
                onPressed: () { Navigator.pop(context); Navigator.pop(context); },
                child: const Text("OK", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.pink), onPressed: () => Navigator.pop(context)),
        title: const Text("Edit Halls", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                decoration: BoxDecoration(color: const Color(0xFFF1B4C4), borderRadius: BorderRadius.circular(20)),
                child: const Text("Edit Halls", style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 30),

            // TAPPABLE Image Picker
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 100, width: 120,
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400)),
                child: _selectedImage != null
                    ? Image.file(_selectedImage!, fit: BoxFit.cover)
                    : existingImageUrl != null
                    ? Image.network(existingImageUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.add, size: 30, color: Colors.grey))
                    : const Icon(Icons.add, size: 30, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 8),
            const Text("Tap to change image", style: TextStyle(color: Colors.grey, fontSize: 12)),

            const SizedBox(height: 20),
            Text(hallName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 20),
            _editField("Edit Capacity", _capacityController),
            _editField("Edit Price", _priceController),
            _editField("Edit Amenities", _amenitiesController),
            _editField("Edit Description", _descriptionController),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(shape: const StadiumBorder(), side: const BorderSide(color: Color(0xFFF1B4C4))), onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.pink)))),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF1B4C4), shape: const StadiumBorder()),
                    onPressed: _isSaving ? null : _saveChanges,
                    child: _isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text("Save Changes", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _editField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(controller: controller, decoration: InputDecoration(hintText: label, contentPadding: const EdgeInsets.symmetric(horizontal: 20), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
    );
  }
}