import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_user.dart';

const customPink = Color(0xFFEFB8C8);

class ManageUsers extends StatefulWidget {
  const ManageUsers({super.key});

  @override
  State<ManageUsers> createState() => _ManageUsersState();
}

class _ManageUsersState extends State<ManageUsers> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: customPink),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Manage Users", style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
              decoration: InputDecoration(
                hintText: "Search Users",
                prefixIcon: const Icon(Icons.search, color: customPink),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.black45)),
              ),
            ),
            const SizedBox(height: 16),

            // Add Users Button
            Container(
              height: 44,
              decoration: BoxDecoration(color: customPink, borderRadius: BorderRadius.circular(8)),
              child: TextButton(
                onPressed: () async {
                  final newUser = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const AddUser()));
                  if (newUser != null && newUser.isNotEmpty) {
                    await FirebaseFirestore.instance.collection('users').add({
                      'name': newUser,
                      'email': '',
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  }
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text("Add Users", style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // User List from Firebase
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: customPink.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('users').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: customPink));
                    }

                    List<Map<String, dynamic>> users = [];

                    if (snapshot.hasData) {
                      users = snapshot.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return {
                          'name': data['name'] ?? data['email'] ?? 'Unknown User',
                          'email': data['email'] ?? '',
                        };
                      }).toList();
                    }

                    // Filter by search
                    if (searchQuery.isNotEmpty) {
                      users = users.where((user) =>
                      user['name'].toString().toLowerCase().contains(searchQuery) ||
                          user['email'].toString().toLowerCase().contains(searchQuery)
                      ).toList();
                    }

                    if (users.isEmpty) {
                      return const Center(child: Text("No users found"));
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: users.length,
                      separatorBuilder: (_, __) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: CustomPaint(painter: DashedLinePainter(), child: const SizedBox(height: 24)),
                      ),
                      itemBuilder: (context, index) {
                        final user = users[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 44, height: 44,
                                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.black54)),
                                child: const Icon(Icons.person, color: Colors.black54),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(user['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                                    Text(user['email'].isNotEmpty ? user['email'] : "User", style: const TextStyle(color: Colors.black54)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.more_vert),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 6;
    const dashSpace = 4;
    double startX = 0;
    final paint = Paint()..color = Colors.black54..strokeWidth = 1;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}