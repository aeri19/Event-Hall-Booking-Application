import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const customPink = Color(0xFFEFB8C8);

class ArchiveHallsPage extends StatefulWidget {
  const ArchiveHallsPage({super.key});

  @override
  State<ArchiveHallsPage> createState() => _ArchiveHallsPageState();
}

class _ArchiveHallsPageState extends State<ArchiveHallsPage> {
  final Set<String> selectedIds = {};

  void _confirmArchive() {
    if (selectedIds.isEmpty) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Are you sure you want to archive this hall?", textAlign: TextAlign.center),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          _pinkButton("Yes, archive", () { Navigator.pop(context); _archiveSelected(); }),
          const SizedBox(height: 12),
          _pinkButton("No, keep the hall", () => Navigator.pop(context)),
        ]),
      ),
    );
  }

  Future<void> _archiveSelected() async {
    for (String id in selectedIds) {
      await FirebaseFirestore.instance.collection('halls').doc(id).update({'archived': true});
    }
    setState(() => selectedIds.clear());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Halls archived", textAlign: TextAlign.center),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("Your hall has been archived successfully", textAlign: TextAlign.center),
          const SizedBox(height: 16),
          _pinkButton("OK", () => Navigator.pop(context)),
        ]),
      ),
    );
  }

  Future<void> _unarchive(String id) async {
    await FirebaseFirestore.instance.collection('halls').doc(id).update({'archived': false});
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Hall unarchived successfully"), backgroundColor: Colors.green));
  }

  Widget _pinkButton(String text, VoidCallback onTap) {
    return SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: customPink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), onPressed: onTap, child: Text(text, style: const TextStyle(color: Colors.white))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back, color: customPink), onPressed: () => Navigator.pop(context)), title: const Text("Archive Halls", style: TextStyle(color: Colors.black)), centerTitle: false),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(alignment: Alignment.centerLeft, child: ElevatedButton(onPressed: _confirmArchive, style: ElevatedButton.styleFrom(backgroundColor: customPink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text("Archive Halls", style: TextStyle(color: Colors.white)))),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('halls').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: customPink));
                final available = snapshot.data!.docs.where((d) => (d.data() as Map)['archived'] != true).toList();
                final archived = snapshot.data!.docs.where((d) => (d.data() as Map)['archived'] == true).toList();
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ...available.map((doc) => _hallCard(doc, false)),
                    if (archived.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text("Archived Halls", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
                      const SizedBox(height: 8),
                      ...archived.map((doc) => _hallCard(doc, true)),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _hallCard(DocumentSnapshot doc, bool isArchived) {
    final data = doc.data() as Map<String, dynamic>;
    final images = data['images'] is List ? List<String>.from(data['images']) : [];
    final imageUrl = images.isNotEmpty ? images[0] : 'https://via.placeholder.com/80';
    return Card(
      color: isArchived ? Colors.grey[300] : Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 2, margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(imageUrl, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 80, height: 80, color: Colors.grey, child: const Icon(Icons.image)))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(data['name'] ?? 'Unknown', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text("Capacity: ${data['capacity'] ?? 0}", style: TextStyle(color: Colors.grey[700])),
              Text("Price: RM ${data['price'] ?? 0}", style: TextStyle(color: Colors.grey[700])),
            ])),
            if (!isArchived) Checkbox(activeColor: customPink, value: selectedIds.contains(doc.id), onChanged: (v) => setState(() => v == true ? selectedIds.add(doc.id) : selectedIds.remove(doc.id))),
            if (isArchived) ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: customPink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), onPressed: () => _unarchive(doc.id), child: const Text("Unarchive", style: TextStyle(color: Colors.white))),
          ],
        ),
      ),
    );
  }
}