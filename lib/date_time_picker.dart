import 'service_confirmation.dart';
import 'package:flutter/material.dart';
import 'model/hall.dart';

const customPink = Color(0xFFEFB8C8);

class DateTimePickerPage extends StatefulWidget {
  final Hall hall;

  DateTimePickerPage({required this.hall});

  @override
  _DateTimePickerPageState createState() => _DateTimePickerPageState();
}

class _DateTimePickerPageState extends State<DateTimePickerPage> {
  DateTime? selectedDate;
  String? selectedTime;

  // Malaysia time zone offset (GMT + 8)
  DateTime get malaysiaNow {
    final now = DateTime.now().toUtc();
    return now.add(Duration(hours: 8));
  }

  List<String> timeSlots = [
    "10:00 AM - 12:00 PM",
    "12:00 PM - 2:00 PM",
    "2:00 PM - 4:00 PM",
    "4:00 PM - 6:00 PM",
    "6:00 PM - 8:00 PM",
  ];

  @override
  void initState() {
    super.initState();
    selectedDate = malaysiaNow;
  }

  List<String> getValidSlots() {
    final now = malaysiaNow;

    bool isToday =
        selectedDate!.day == now.day &&
            selectedDate!.month == now.month &&
            selectedDate!.year == now.year;

    if (!isToday) return timeSlots;

    return timeSlots.where((slot) {
      final endPart = slot.split('-')[1].trim();
      final endHour = int.parse(endPart.split(":")[0]);
      final isPM = endPart.contains("PM");

      int hour24 = endHour;
      if (isPM && endHour != 12) hour24 += 12;
      if (!isPM && endHour == 12) hour24 = 0;

      return hour24 > now.hour;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final validSlots = getValidSlots();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Select Date & Time"),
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
          children: [
            ListTile(
              title: Text(
                "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
              ),
              trailing: Icon(Icons.calendar_today, color: customPink),
              onTap: () async {
                DateTime malaysia =
                DateTime.now().toUtc().add(Duration(hours: 8));

                DateTime adjustedInitial = DateTime(
                  malaysia.year,
                  malaysia.month,
                  malaysia.day,
                );

                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: adjustedInitial,
                  firstDate: adjustedInitial,
                  lastDate: DateTime(2026, 12, 31),
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData(
                        colorScheme: ColorScheme.light(
                          primary: customPink,        // header + selected date
                          onPrimary: Colors.white,    // text on pink areas
                          surface: Colors.white,      // calendar background
                          onSurface: Colors.black,    // normal text
                        ),
                        textButtonTheme: TextButtonThemeData(
                          style: TextButton.styleFrom(
                            backgroundColor: customPink,   // ✅ pink background
                            foregroundColor: Colors.white, // ✅ white text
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
                  });
                }
              },
            ),

            SizedBox(height: 20),
            Text(
              "Select Time Slot",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),

            Expanded(
              child: validSlots.isEmpty
                  ? Center(
                child: Text(
                  "No more available slots today.\nPlease pick another day.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              )

                  : ListView(
                children: validSlots.map((time) {
                  return ListTile(

                    title: Text(time),
                    trailing: selectedTime == time
                        ? Icon(Icons.check, color: customPink)
                        : null,
                    onTap: () {
                      setState(() {
                        selectedTime = time;
                      });
                    },
                  );
                }).toList(),
              ),
            ),

            ElevatedButton(
              onPressed: selectedTime == null
                  ? null
                  : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ServiceCustomizationPage(
                      hall: widget.hall,
                      date: selectedDate!,
                      time: selectedTime!,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: customPink,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                minimumSize: Size(double.infinity, 50),
              ),
              child: Text("Next: Select Services"),
            ),
          ],
        ),
      ),
    );
  }
}


