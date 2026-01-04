import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'booking_model.dart';
import 'booking_card.dart';
import 'edit_booking_page.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {

  void _editBooking(BookingModel oldBooking) async {
    final updatedBooking = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditBookingPage(booking: oldBooking),
      ),
    );

    if (updatedBooking != null && updatedBooking is BookingModel) {
      // Update in Firebase
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(oldBooking.id)
          .update({
        'hallName': updatedBooking.hallName,
        'date': updatedBooking.date,
        'time': updatedBooking.time,
        'price': updatedBooking.price,
      });
    }
  }

  Future<void> _updateBookingStatus(String bookingId, String newStatus) async {
    await FirebaseFirestore.instance
        .collection('bookings')
        .doc(bookingId)
        .update({'status': newStatus});
  }

  void _showCancelConfirmationDialog(BuildContext context, BookingModel booking) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        contentPadding: EdgeInsets.zero,
        content: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Are you sure you want to cancel this booking?",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _updateBookingStatus(booking.id, 'Cancelled');
                    _showCancelSuccessDialog(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF3B0C3),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Yes, Cancel"),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF3B0C3),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("No, Keep Booking"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCancelSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        contentPadding: EdgeInsets.zero,
        content: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Booking Cancelled",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                "Your booking has been cancelled successfully.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF3B0C3),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("OK"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get the current user's email
    final currentUser = FirebaseAuth.instance.currentUser;
    final userEmail = currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Color(0xFFEFB8C8),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "My Bookings",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.home,
              color: Color(0xFFEFB8C8),
            ),
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      // StreamBuilder to fetch bookings and filter by current user
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFEFB8C8)),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No bookings yet"));
          }

          // Convert Firebase docs to BookingModel and filter by current user
          print('DEBUG: Current user email: $userEmail'); // Debug
          print('DEBUG: Total bookings found: ${snapshot.data!.docs.length}'); // Debug
          
          // Get docs and sort by createdAt (most recently added first)
          final docs = snapshot.data!.docs.toList();
          docs.sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;
            final aTime = aData['createdAt'];
            final bTime = bData['createdAt'];
            if (aTime == null || bTime == null) return 0;
            return bTime.compareTo(aTime); // Descending (newest first)
          });
          
          List<BookingModel> bookings = docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final services = List<String>.from(data['services'] ?? []);
            print('DEBUG: Booking userEmail: ${data['userEmail']}'); // Debug

            return BookingModel(
              id: doc.id,
              hallName: data['hallName'] ?? '',
              date: data['date'] ?? '',
              time: data['time'] ?? '',
              status: data['status'] ?? 'Upcoming',
              price: (data['price'] ?? 0).toDouble(),
              catering: services.contains('Catering'),
              avEquipment: services.contains('AV Equipment'),
              decoration: services.contains('Decoration'),
              userEmail: data['userEmail'] ?? '',
            );
          }).where((booking) {
            // Filter: show only bookings for the current user (case-insensitive)
            final bookingEmail = booking.userEmail.toLowerCase().trim();
            final currentEmail = userEmail.toLowerCase().trim();
            return bookingEmail == currentEmail && currentEmail.isNotEmpty;
          }).toList();

          if (bookings.isEmpty) {
            return const Center(child: Text("No bookings yet"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              return BookingCard(
                booking: booking,
                onEdit: () => _editBooking(booking),
                onCancel: () => _showCancelConfirmationDialog(context, booking),
              );
            },
          );
        },
      ),
    );
  }
}