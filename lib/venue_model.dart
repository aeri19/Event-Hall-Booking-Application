class Venue {
  final int id;
  final String name;
  final String tagline;
  final String category;
  final String description;
  final String imageUrl;
  final bool isFeatured;
  final List<Hall> halls;

  const Venue({
    required this.id,
    required this.name,
    required this.tagline,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.isFeatured,
    required this.halls,
  });
}

class Hall {
  final String name;
  final double price;
  final int capacity;
  final String description;
  final List<String> images;      // Add this
  final List<String> amenities;

  const Hall({
    required this.name,
    required this.price,
    required this.capacity,
    required this.description,
    this.images = const [],        // default empty list
    this.amenities = const [],
  });
}
