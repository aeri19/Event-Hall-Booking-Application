import 'package:flutter/material.dart';
import 'model/hall.dart';
import 'date_time_picker.dart';

const customPink = Color(0xFFEFB8C8);

class HallDetails extends StatelessWidget {
  final Hall hall;
  const HallDetails({super.key, required this.hall});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(hall.name),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: customPink),
          onPressed: () => Navigator.pop(context),
        ),

      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: hall.images.length,
                itemBuilder: (context, index) {
                  final imageUrl = hall.images[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        imageUrl,
                        width: 300,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: progress.expectedTotalBytes != null
                                  ? progress.cumulativeBytesLoaded /
                                  progress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.error, size: 100),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hall.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text("Capacity: ${hall.capacity}"),
            const SizedBox(height: 8),
            Text("Base Price: RM${hall.price.toStringAsFixed(2)}"),
            const SizedBox(height: 16),
            const Text("Amenities:", style: TextStyle(fontWeight: FontWeight.bold)),
            ...hall.amenities.map((a) => Text("• $a")).toList(),
            const Spacer(),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DateTimePickerPage(hall: hall),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: customPink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
                child: const Text("Next: Select Date & Time"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
