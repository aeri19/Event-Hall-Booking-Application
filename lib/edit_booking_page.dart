// lib/screens/edit_booking_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'booking_model.dart';

const customPink = Color(0xFFF3B0C3);

class EditBookingPage extends StatefulWidget {
  final BookingModel booking;

  const EditBookingPage({super.key, required this.booking});

  @override
  State<EditBookingPage> createState() => _EditBookingPageState();
}

class _EditBookingPageState extends State<EditBookingPage> {
  late bool _cateringChecked;
  late bool _avEquipmentChecked;
  late bool _decorationChecked;

  late double _totalPrice;
  late double _baseHallPrice;

  late DateTime _selectedDate;
  late String _selectedTime;

  late TextEditingController _dateController;
  late TextEditingController _timeController;

  final double cateringPrice = 2000;
  final double avEquipmentPrice = 1000;
  final double decorationPrice = 800;

  final Map<String, double> hallPrices = const {
    "Grand Ballroom": 8000,
    "Skyview Hall": 4000,
    "Garden Hall": 1600,
  };

  @override
  void initState() {
    super.initState();

    _cateringChecked = widget.booking.catering;
    _avEquipmentChecked = widget.booking.avEquipment;
    _decorationChecked = widget.booking.decoration;

    _selectedTime = widget.booking.time;
    // Use the booking's price as base price (in case hall name isn't in hardcoded map)
    _baseHallPrice = hallPrices[widget.booking.hallName] ?? widget.booking.price;

    final parts = widget.booking.date.split('/');
    _selectedDate = DateTime(
      int.parse(parts[2]),
      int.parse(parts[1]),
      int.parse(parts[0]),
    );

    _dateController = TextEditingController(text: widget.booking.date);
    _timeController = TextEditingController(text: widget.booking.time);

    _updateTotalPrice();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  void _updateTotalPrice() {
    double total = _baseHallPrice;
    if (_cateringChecked) total += cateringPrice;
    if (_avEquipmentChecked) total += avEquipmentPrice;
    if (_decorationChecked) total += decorationPrice;

    setState(() => _totalPrice = total);
  }

  void _toggleAddOn(String name, bool? value) {
    if (value == null) return;

    setState(() {
      if (name == "Catering") _cateringChecked = value;
      if (name == "AV Equipment") _avEquipmentChecked = value;
      if (name == "Decoration") _decorationChecked = value;
      _updateTotalPrice();
    });
  }

  // ================= DATE PICKER =================
  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2027),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: customPink,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text =
        "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  // ================= TIME PICKER =================
  Future<void> _selectTime(BuildContext context) async {
    const slots = [
      "10:00 AM - 12:00 PM",
      "12:00 PM - 2:00 PM",
      "2:00 PM - 4:00 PM",
      "4:00 PM - 6:00 PM",
      "6:00 PM - 8:00 PM",
    ];

    String? tempSelected = _selectedTime;

    final picked = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                "Select Time Slot",
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                height: 240,
                width: double.maxFinite,
                child: ListView.builder(
                  itemCount: slots.length,
                  itemBuilder: (context, index) {
                    final slot = slots[index];
                    final isSelected = slot == tempSelected;

                    return InkWell(
                      onTap: () {
                        setDialogState(() {
                          tempSelected = slot;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              slot,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check, color: customPink),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: customPink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("CANCEL"),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: customPink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context, tempSelected),
                  child: const Text("OK"),
                ),
              ],
            );
          },
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _timeController.text = picked;
      });
    }
  }

  // ================= SUCCESS POPUP =================
  void _showSuccessDialog(BookingModel updated) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Changes Saved",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                "Your booking has been updated successfully.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: customPink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    Navigator.pop(context, updated); // return booking
                  },
                  child: const Text(
                    "OK",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveChanges() async {
    // Build services list based on checked add-ons
    List<String> services = [];
    if (_cateringChecked) services.add('Catering');
    if (_avEquipmentChecked) services.add('AV Equipment');
    if (_decorationChecked) services.add('Decoration');

    // Update the booking in Firebase
    await FirebaseFirestore.instance
        .collection('bookings')
        .doc(widget.booking.id)
        .update({
      'date': _dateController.text,
      'time': _selectedTime,
      'services': services,
      'price': _totalPrice,
    });

    final updated = BookingModel(
      id: widget.booking.id,
      hallName: widget.booking.hallName,
      date: _dateController.text,
      time: _selectedTime,
      catering: _cateringChecked,
      avEquipment: _avEquipmentChecked,
      decoration: _decorationChecked,
      price: _totalPrice,
      status: widget.booking.status,
    );

    _showSuccessDialog(updated);
  }

  Widget _inputField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _addOn(String name, double price, bool checked) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Checkbox(
              value: checked,
              activeColor: customPink,
              onChanged: (v) => _toggleAddOn(name, v),
            ),
            Text(name),
          ],
        ),
        Text("RM ${price.toStringAsFixed(0)}"),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: customPink),
        title: const Text("Edit Booking", style: TextStyle(color: Colors.black)
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.booking.hallName,
                style:
                const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            GestureDetector(
              onTap: () => _selectDate(context),
              child: AbsorbPointer(child: _inputField("Date", _dateController)),
            ),
            const SizedBox(height: 15),

            GestureDetector(
              onTap: () => _selectTime(context),
              child: AbsorbPointer(child: _inputField("Time", _timeController)),
            ),

            const SizedBox(height: 25),
            const Text("Add-on Services",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            _addOn("Catering", cateringPrice, _cateringChecked),
            _addOn("AV Equipment", avEquipmentPrice, _avEquipmentChecked),
            _addOn("Decoration", decorationPrice, _decorationChecked),

            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total Price",
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("RM ${_totalPrice.toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: customPink,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  "Save Changes",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
