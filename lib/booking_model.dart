class BookingModel {
  final String id;
  final String hallName;
  final String date;
  final String time;
  final String status;
  final bool catering;
  final bool avEquipment;
  final bool decoration;
  final double totalPrice;
  final double price;
  final String userEmail;

  BookingModel({
    required this.id,
    required this.hallName,
    required this.date,
    required this.time,
    required this.status,
    required this.price,
    this.catering = false,
    this.avEquipment = false,
    this.decoration = false,
    this.totalPrice = 0.0,
    this.userEmail = '',
  });
}


