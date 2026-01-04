import 'package:flutter/material.dart';
import 'BookingMainPage.dart';
import 'signup_page.dart';

const customPink = Color(0xFFEFB8C8);

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  final _messageController = TextEditingController();

  DateTime? selectedDate;
  String? selectedTimeSlot;

  String? eventType;
  String? hallType;

  final List<String> eventTypes = [
    'Wedding',
    'Birthday Party',
    'Corporate Event',
  ];

  final List<String> hallTypes = [
    'Majestic Hall',
    'Royal Garden',
    'SkyView Hall',
  ];

  final List<String> timeSlots = [
    "10:00 AM - 12:00 PM",
    "12:00 PM - 2:00 PM",
    "2:00 PM - 4:00 PM",
    "4:00 PM - 6:00 PM",
    "6:00 PM - 8:00 PM",
  ];

  DateTime get malaysiaNow =>
      DateTime.now().toUtc().add(const Duration(hours: 8));

  List<String> getValidSlots() {
    if (selectedDate == null) return timeSlots;

    final now = malaysiaNow;
    final isToday =
        selectedDate!.day == now.day &&
            selectedDate!.month == now.month &&
            selectedDate!.year == now.year;

    if (!isToday) return timeSlots;

    return timeSlots.where((slot) {
      final end = slot.split('-')[1].trim();
      final hour = int.parse(end.split(':')[0]);
      final isPM = end.contains('PM');

      int hour24 = hour;
      if (isPM && hour != 12) hour24 += 12;
      if (!isPM && hour == 12) hour24 = 0;

      return hour24 > now.hour;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final validSlots = getValidSlots();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: customPink,
        foregroundColor: Colors.black,
        title: const Text('Book Event', style: TextStyle(fontFamily: 'Lora')),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              _label('Name'),
              _input(_nameController, 'Enter your name'),

              _label('Email'),
              _input(_emailController, 'Enter your email',
                  keyboard: TextInputType.emailAddress),

              _label('Phone'),
              _input(_phoneController, 'Enter phone number',
                  keyboard: TextInputType.phone),

              _label('Event Type'),
              _dropdown(eventTypes, eventType,
                      (v) => setState(() => eventType = v)),

              _label('Hall Type'),
              _dropdown(hallTypes, hallType,
                      (v) => setState(() => hallType = v)),

              _label('Event Date'),
              TextFormField(
                controller: _dateController,
                readOnly: true,
                decoration: _decoration('Select date'),
                validator: (v) =>
                v == null || v.isEmpty ? 'Required' : null,
                onTap: _pickDate,
              ),

              _label('Event Time Slot'),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: validSlots.isEmpty
                      ? [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No available slots for this date',
                        style: TextStyle(color: Colors.red),
                      ),
                    )
                  ]
                      : validSlots.map((slot) {
                    return ListTile(
                      title: Text(slot),
                      trailing: selectedTimeSlot == slot
                          ? const Icon(Icons.check,
                          color: customPink)
                          : null,
                      onTap: () {
                        setState(() {
                          selectedTimeSlot = slot;
                        });
                      },
                    );
                  }).toList(),
                ),
              ),

              _label('Additional Message'),
              TextFormField(
                controller: _messageController,
                maxLines: 4,
                decoration:
                _decoration('Optional notes about your event'),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: customPink,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _submit,
                  child: const Text(
                    'SUBMIT BOOKING',
                    style: TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ✅ Sign Up Button at the bottom
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SignupPage(), // Make sure SignUpPage exists
                      ),
                    );
                  },
                  child: const Text(
                    "Don't have an account? Sign up",
                    style: TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 16,
                        color: customPink,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    DateTime malaysia = malaysiaNow;

    final picked = await showDatePicker(
      context: context,
      initialDate: malaysia,
      firstDate: malaysia,
      lastDate: DateTime(2026, 12, 31),
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            colorScheme: const ColorScheme.light(
              primary: customPink,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                backgroundColor: customPink,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        selectedTimeSlot = null;
        _dateController.text =
        '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate() &&
        eventType != null &&
        hallType != null &&
        selectedTimeSlot != null) {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Booking Submitted!',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Thank you for your booking. We will contact you soon.',
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: customPink,
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const BookingMainPage(),
                ),
              );
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 6),
    child: Text(
      text,
      style:
      const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  );

  Widget _input(TextEditingController c, String hint,
      {TextInputType keyboard = TextInputType.text}) {
    return TextFormField(
      controller: c,
      keyboardType: keyboard,
      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
      decoration: _decoration(hint),
    );
  }

  Widget _dropdown(
      List<String> items,
      String? value,
      Function(String?) onChanged,
      ) {
    return DropdownButtonFormField<String>(
      value: value,
      validator: (v) => v == null ? 'Required' : null,
      decoration: _decoration('Select'),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: onChanged,
    );
  }

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _messageController.dispose();
    super.dispose();
  }
}
