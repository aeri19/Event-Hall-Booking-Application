import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_details_screen.dart';

const customPink = Color(0xFFEFB8C8);

class EditHallsScreen extends StatefulWidget {
  const EditHallsScreen({super.key});

  @override
  State<EditHallsScreen> createState() => _EditHallsScreenState();
}

class _EditHallsScreenState extends State<EditHallsScreen> {
  String? selectedHallId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        title: const Text("Edit Halls", style: TextStyle(color: customPink)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
              onPressed: () {
                if (selectedHallId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a hall to edit")));
                  return;
                }
                Navigator.push(context, MaterialPageRoute(builder: (_) => EditDetailsScreen(hallId: selectedHallId!)));
              },
              child: const Text("Edit Halls"),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('halls').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: customPink));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No halls found"));
                  }
                  return ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      final doc = snapshot.data!.docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final images = data['images'] is List ? List<String>.from(data['images']) : [];
                      final imageUrl = images.isNotEmpty ? images[0] : 'https://via.placeholder.com/100';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: Image.network(imageUrl, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 50, height: 50, color: Colors.grey[300], child: const Icon(Icons.image))),
                          title: Text(data['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("Capacity: ${data['capacity'] ?? 0}\nPrice: RM ${data['price'] ?? 0}"),
                          trailing: Checkbox(
                            value: selectedHallId == doc.id,
                            onChanged: (val) => setState(() => selectedHallId = val == true ? doc.id : null),
                            activeColor: customPink,
                          ),
                        ),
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