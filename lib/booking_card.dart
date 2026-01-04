import 'package:flutter/material.dart';
import 'booking_model.dart';

class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onEdit,
    required this.onCancel,
  });

  Color getStatusColor() {

    switch (booking.status) {
      case "Upcoming":
        return Colors.black;
      case "Confirmed":
        return Colors.black;
      case "Cancelled":
        return const Color(0xFFF3B0C3);
      default:
        return Colors.grey;
    }
  }

  Color getStatusBackgroundColor() {
    switch (booking.status) {
      case "Cancelled":
      // This is the light pink color used for the 'Cancelled' background
        return const Color(0xFFFEE7E9);
      default:
        return Colors.green[50] ?? const Color(0xFFF1F8E9);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCancelled = booking.status == "Cancelled";
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: Colors.black26,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hall Name
          Text(
            booking.hallName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          // Date + Time
          Text("${booking.date}, ${booking.time}"),

          const SizedBox(height: 6),

          // Status tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: getStatusBackgroundColor(),
              borderRadius: BorderRadius.circular(6),
              border: isCancelled
                  ? Border.all(color: const Color(0xFFF3B0C3), width: 1)
                  : null,
            ),
            child: Text(
              booking.status,
              style: TextStyle(
                color: getStatusColor(),
                fontWeight: isCancelled ? FontWeight.bold : FontWeight.w400,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Buttons: Edit + Cancel
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // EDIT BUTTON
              ElevatedButton(
                onPressed: isCancelled ? null : onEdit,
                style: ElevatedButton.styleFrom(
                    backgroundColor: isCancelled ? Colors.grey : const Color(0xFFF3B0C3), // soft pink
                    foregroundColor: isCancelled ? Colors.grey : Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)
                    )
                ),

                child: const Text("Edit"),
              ),

              const SizedBox(width: 10),

              // CANCEL BUTTON
              ElevatedButton(
                onPressed: isCancelled ? null : onCancel,
                style: ElevatedButton.styleFrom(
                    backgroundColor: isCancelled ? Colors.grey : const Color(0xFFF3B0C3),
                    foregroundColor: isCancelled ? Colors.grey : Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)
                    )
                ),
                child: const Text("Cancel"),
              ),
            ],
          )
        ],
      ),
    );
  }
}

