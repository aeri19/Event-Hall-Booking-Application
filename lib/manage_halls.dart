import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_hall_screen.dart';
import 'edit_hall_screen.dart';
import 'archive_halls.dart';
import 'delete_halls.dart';

const customPink = Color(0xFFEFB8C8);

class ManageHalls extends StatelessWidget {
  const ManageHalls({super.key});

  Widget actionChip(BuildContext context, String text, Widget page) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: customPink,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onPressed: () =>
          Navigator.push(context, MaterialPageRoute(builder: (context) => page)),
      child: Text(text),
    );
  }

  Widget hallCard({
    required String title,
    required int capacity,
    required double price,
    required String description,
    required String imageUrl,
    required bool isArchived,
  }) {
    return Card(
      color: isArchived ? Colors.grey.shade100 : Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                imageUrl,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 90,
                  height: 90,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, size: 40),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        decoration: isArchived
                            ? TextDecoration.lineThrough
                            : null,
                      )),
                  const SizedBox(height: 4),
                  Text("Capacity: $capacity"),
                  Text("Price: RM ${price.toStringAsFixed(2)}/hr"),
                  const SizedBox(height: 6),
                  Text(description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade700)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isArchived ? Colors.red[100] : Colors.green[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                isArchived ? "Archived" : "Available",
                style: TextStyle(
                  color: isArchived ? Colors.red : Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Halls"),
        leading: const BackButton(color: customPink),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: "Search halls",
                prefixIcon: const Icon(Icons.search),
                border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                actionChip(context, "+ ADD HALL", const AddHallScreen()),
                actionChip(context, "EDIT", const EditHallsScreen()),
                actionChip(context, "ARCHIVE", const ArchiveHallsPage()),
                actionChip(context, "DELETE", const DeleteHallsPage()),
              ],
            ),
            const SizedBox(height: 16),
            // StreamBuilder to fetch halls from Firebase
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('halls').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(color: customPink));
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No halls added yet"));
                  }

                  return ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      final doc = snapshot.data!.docs[index];
                      final data = doc.data() as Map<String, dynamic>;

                      // Parse images array
                      List<String> parseList(dynamic value) {
                        if (value == null) return [];
                        if (value is List) return List<String>.from(value);
                        if (value is String) return value.split(',').map((e) => e.trim()).toList();
                        return [];
                      }

                      final images = parseList(data['images']);
                      final imageUrl =
                      images.isNotEmpty ? images[0] : 'https://via.placeholder.com/300';

                      final bool isArchived = data['archived'] == true;

                      return hallCard(
                        title: (data['name'] ?? 'Unknown Hall').toString().toUpperCase(),
                        capacity: data['capacity'] ?? 0,
                        price: (data['price'] ?? 0).toDouble(),
                        description: data['description'] ?? 'No description',
                        imageUrl: imageUrl,
                        isArchived: isArchived,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
