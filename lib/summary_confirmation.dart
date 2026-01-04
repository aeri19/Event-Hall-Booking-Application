import 'my_bookings_page.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main.dart';
import 'model/hall.dart';

const customPink = Color(0xFFEFB8C8);

class SummaryConfirmationPage extends StatelessWidget {
  final Hall hall;
  final DateTime date;
  final String time;
  final Map<String, bool> selectedServices;
  final double totalPrice;

  const SummaryConfirmationPage({
    super.key,
    required this.hall,
    required this.date,
    required this.time,
    required this.selectedServices,
    required this.totalPrice,
  });

  // Save booking with userId
  Future<void> _saveBookingToFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    print('DEBUG: Saving booking for user: ${user?.email}'); // Debug line
    await FirebaseFirestore.instance.collection('bookings').add({
      'hallName': hall.name,
      'date': '${date.day}/${date.month}/${date.year}',
      'time': time,
      'services': selectedServices.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList(),
      'price': totalPrice,
      'status': 'Upcoming',
      'createdAt': FieldValue.serverTimestamp(),
      'userId': user?.uid ?? '',
      'userEmail': user?.email ?? '',
    });
    print('DEBUG: Booking saved successfully!'); // Debug line
  }

  @override
  Widget build(BuildContext context) {
    final servicesList = selectedServices.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Booking Summary",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: customPink),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hall.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Text("Date: ${date.day}/${date.month}/${date.year}"),
            Text("Time: $time"),

            const SizedBox(height: 16),
            const Text(
              "Selected Services:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),

            if (servicesList.isEmpty)
              const Text("None")
            else
              ...servicesList.map((s) => Text("• $s")),

            const SizedBox(height: 16),
            Text(
              "Final Price: RM${totalPrice.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: customPink,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  "Confirm Booking",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: () async {  // ← ADD async HERE
                  // ← ADD THIS: Save to Firebase first
                  await _saveBookingToFirebase();

                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (dialogContext) => AlertDialog(
                      backgroundColor: Colors.white,
                      title: const Text("Booking Confirmed!"),
                      content: Text(
                        "Your booking for ${hall.name} on "
                            "${date.day}/${date.month}/${date.year} at $time is confirmed.",
                      ),
                      actions: [
                        TextButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: customPink,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            Navigator.popUntil(
                              context,
                                  (route) => route.isFirst,
                            );
                          },
                          child: const Text("OK"),
                        ),
                        TextButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: customPink,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MyBookingsPage(),
                              ),
                                  (route) => route.isFirst,
                            );
                          },
                          child: const Text("Show My Booking"),
                        ),
                      ],
                    ),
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