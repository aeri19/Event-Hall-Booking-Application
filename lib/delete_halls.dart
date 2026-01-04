import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const customPink = Color(0xFFEFB8C8);

class DeleteHallsPage extends StatefulWidget {
  const DeleteHallsPage({super.key});

  @override
  State<DeleteHallsPage> createState() => _DeleteHallsPageState();
}

class _DeleteHallsPageState extends State<DeleteHallsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: customPink),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Manage Halls", style: TextStyle(color: Colors.black)),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('halls').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: customPink));
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No halls found"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final bool isArchived = data['archived'] == true;

              return Card(
                color: isArchived
                    ? Colors.grey.shade100
                    : Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data['name'] ?? 'Unknown',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                decoration: isArchived
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text("Capacity: ${data['capacity'] ?? 0}"),
                            Text("Price: RM ${data['price'] ?? 0}"),
                            if (isArchived)
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Text(
                                  "DELETED",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      /// 🔴 DELETE
                      if (!isArchived)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection('halls')
                                .doc(doc.id)
                                .update({'archived': true});
                          },
                        ),

                      /// 🔁 RESTORE
                      if (isArchived)
                        IconButton(
                          icon: const Icon(Icons.restore, color: Colors.green),
                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection('halls')
                                .doc(doc.id)
                                .update({'archived': false});
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
