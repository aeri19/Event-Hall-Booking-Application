import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VenuesPage extends StatelessWidget {
  const VenuesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'MAJESTIC HALL',
          style: TextStyle(
            fontFamily: 'Lora',
            fontWeight: FontWeight.w700,
            fontSize: 24,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('halls')
            .where('archived', isEqualTo: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No venues available',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final halls = snapshot.data!.docs;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'OUR VENUES',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFEFB8C8),
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Discover our exquisite event spaces',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 40),

              ...halls.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final images = List<String>.from(data['images'] ?? []);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 30),
                  child: VenueCard(
                    title: data['name'] ?? 'Unknown Hall',
                    description: data['description'] ?? '',
                    capacity: data['capacity'] ?? 0,
                    price: (data['price'] as num).toDouble(),
                    image: images.isNotEmpty
                        ? images.first
                        : 'https://via.placeholder.com/400x200',
                    features: List<String>.from(data['amenities'] ?? []),
                  ),
                );
              }).toList(),

              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }
}

/* =========================
   VENUE CARD WIDGET
   ========================= */

class VenueCard extends StatelessWidget {
  final String title;
  final String description;
  final int capacity;
  final double price;
  final String image;
  final List<String> features;

  const VenueCard({
    super.key,
    required this.title,
    required this.description,
    required this.capacity,
    required this.price,
    required this.image,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              image: DecorationImage(
                image: NetworkImage(image),
                fit: BoxFit.cover,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFEFB8C8),
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  description,
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontSize: 16,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    _detailItem(Icons.people, 'Capacity', '$capacity guests'),
                    const SizedBox(width: 30),
                    _detailItem(Icons.attach_money, 'Starting from',
                        'RM ${price.toStringAsFixed(2)}'),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  'Features:',
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: features.map((feature) {
                    return Chip(
                      label: Text(feature),
                      backgroundColor:
                      const Color(0xFFEFB8C8).withOpacity(0.1),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFEFB8C8), size: 20),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
