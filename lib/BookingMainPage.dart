import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; //State handling for search & filters
import 'package:cached_network_image/cached_network_image.dart'; //Cache images for performance
import 'package:shared_preferences/shared_preferences.dart'; //Save filter preferences locally
import 'package:cloud_firestore/cloud_firestore.dart'; //Real-time hall data retrieval
import 'model/hall.dart';
import 'hall_details.dart';
import 'my_bookings_page.dart';

const customPink = Color(0xFFEFB8C8);

final minCapacityProvider = StateProvider<int?>((ref) => null);
final maxPriceProvider = StateProvider<double?>((ref) => null);
final selectedAmenityProvider = StateProvider<String?>((ref) => null);
final searchQueryProvider = StateProvider<String>((ref) => ''); //Support real time search based on hall names

class BookingMainPage extends ConsumerStatefulWidget {
  const BookingMainPage({super.key});

  @override
  ConsumerState<BookingMainPage> createState() => _BookingMainPageState();
}

class _BookingMainPageState extends ConsumerState<BookingMainPage> {
  List<String> allAmenities = [
    "Stage", "AV Equipment", "Catering", "Projector", "WiFi", "Decoration", "Outdoor", "Garden View",
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedFilters();
  }

  Future<void> _loadSavedFilters() async {
    final prefs = await SharedPreferences.getInstance();
    ref.read(minCapacityProvider.notifier).state = prefs.getInt('minCapacity');
    ref.read(maxPriceProvider.notifier).state = prefs.getDouble('maxPrice');
    ref.read(selectedAmenityProvider.notifier).state = prefs.getString('selectedAmenity');
  }

  Future<void> _saveFilters() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('minCapacity', ref.read(minCapacityProvider) ?? 0);
    await prefs.setDouble('maxPrice', ref.read(maxPriceProvider) ?? 0);
    await prefs.setString('selectedAmenity', ref.read(selectedAmenityProvider) ?? '');
  }

  void _showFilterDialog() {
    int? tempCapacity = ref.read(minCapacityProvider);
    double? tempPrice = ref.read(maxPriceProvider);
    String? tempAmenity = ref.read(selectedAmenityProvider);
    final dropdownItems = ["Any", ...allAmenities];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Filter Halls"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Minimum Capacity"),
                onChanged: (v) => tempCapacity = int.tryParse(v),
              ),
              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Maximum Price"),
                onChanged: (v) => tempPrice = double.tryParse(v),
              ),
              DropdownButtonFormField<String>(
                value: tempAmenity == null || tempAmenity!.isEmpty ? "Any" : tempAmenity,
                decoration: const InputDecoration(labelText: "Amenity"),
                items: dropdownItems.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                onChanged: (v) => tempAmenity = v == "Any" ? null : v,
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(minCapacityProvider.notifier).state = tempCapacity;
              ref.read(maxPriceProvider.notifier).state = tempPrice;
              ref.read(selectedAmenityProvider.notifier).state = tempAmenity;
              _saveFilters();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white),
            child: const Text("Apply"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(searchQueryProvider);
    final minCap = ref.watch(minCapacityProvider);
    final maxP = ref.watch(maxPriceProvider);
    final amenity = ref.watch(selectedAmenityProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Event Halls Booking"),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: customPink),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: customPink),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
              decoration: const InputDecoration(
                hintText: "Search halls...",
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('halls').snapshots(), //Ensure Up-to-date hall data, Graceful handling data, No app crash during data fetching
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: customPink));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No halls available"));
                }

                List<Hall> halls = snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return Hall(
                    name: data['name'] ?? '',
                    capacity: data['capacity'] ?? 0,
                    price: (data['price'] ?? 0).toDouble(),
                    description: data['description'] ?? '',
                    amenities: List<String>.from(data['amenities'] ?? []),
                    images: List<String>.from(data['images'] ?? ['https://via.placeholder.com/300']),
                  );
                }).toList();

                List<Hall> filteredHalls = halls.where((hall) {
                  final matchesCapacity = (minCap == null || minCap == 0) || hall.capacity >= minCap;
                  final matchesPrice = (maxP == null || maxP == 0) || hall.price <= maxP;
                  final matchesAmenity = (amenity == null || amenity.isEmpty || amenity == "Any") || hall.amenities.contains(amenity);
                  final matchesSearch = hall.name.toLowerCase().contains(search.toLowerCase());
                  return matchesCapacity && matchesPrice && matchesAmenity && matchesSearch;
                }).toList();

                return ListView.builder(
                  itemCount: filteredHalls.length,
                  itemBuilder: (context, i) {
                    final hall = filteredHalls[i];
                    return Card(
                      color: Colors.white,
                      child: ListTile(
                        leading: CachedNetworkImage( //Reduce loading time, Improve scrolling performance, Reduce repeated network requests
                        imageUrl: hall.images.isNotEmpty ? hall.images.first : 'https://via.placeholder.com/300',
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const CircularProgressIndicator(),
                          errorWidget: (context, url, error) => const Icon(Icons.error),
                        ),
                        title: Text(hall.name),
                        subtitle: Text("Capacity: ${hall.capacity}\nPrice: RM${hall.price}"),
                        trailing: const Icon(Icons.arrow_forward, color: customPink),
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => HallDetails(hall: hall)));
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyBookingsPage()));
              },
              style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white),
              child: const Text("Show My Bookings"),
            ),
          ),
        ],
      ),
    );
  }
}
