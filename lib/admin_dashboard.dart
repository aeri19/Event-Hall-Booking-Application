import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'manage_halls.dart';
import 'manage_users.dart';
import 'all_booking.dart';

const customPink = Color(0xFFEFB8C8);

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Widget statCard(BuildContext context, String title, String value, {VoidCallback? onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(border: Border.all(color: Colors.black12), borderRadius: BorderRadius.circular(8)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ]),
        ),
      ),
    );
  }

  Widget quickButton(BuildContext context, String text, Widget page) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        actions: [IconButton(tooltip: "All Bookings", icon: const Icon(Icons.list_alt), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AllBookings())))],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // Dynamic Halls Count
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('halls').where('archived', isNotEqualTo: true).snapshots(),
              builder: (context, snapshot) {
                final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                return statCard(context, "Total Halls", count.toString());
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Dynamic Bookings Count
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('bookings').where('status', isEqualTo: 'Upcoming').snapshots(),
                  builder: (context, snapshot) {
                    final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                    return statCard(context, "Active Bookings", count.toString(), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AllBookings())));
                  },
                ),
                const SizedBox(width: 12),
                // Dynamic Users Count
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('users').snapshots(),
                  builder: (context, snapshot) {
                    final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                    return statCard(context, "Users", count.toString());
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text("Quick Actions", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(children: [quickButton(context, "Manage Halls", const ManageHalls()), const SizedBox(width: 12), quickButton(context, "Manage Users", const ManageUsers())]),
            const SizedBox(height: 24),
            const Text("Recent Bookings", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            // Dynamic Recent Bookings
            Container(
              decoration: BoxDecoration(border: Border.all(color: customPink), borderRadius: BorderRadius.circular(12)),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('bookings').orderBy('createdAt', descending: true).limit(4).snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text("No recent bookings"));
                  return ListView.separated(
                    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: snapshot.data!.docs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                      return ListTile(
                        leading: const CircleAvatar(backgroundColor: customPink, child: Icon(Icons.person, color: Colors.white)),
                        title: Text(data['userEmail'] ?? 'Guest'),
                        subtitle: Text(data['hallName'] ?? 'Unknown Hall'),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: data['status'] == 'Confirmed' ? Colors.green[100] : Colors.orange[100], borderRadius: BorderRadius.circular(4)),
                          child: Text(data['status'] ?? 'Upcoming', style: TextStyle(color: data['status'] == 'Confirmed' ? Colors.green : Colors.orange, fontSize: 12)),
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