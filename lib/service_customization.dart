import 'BookingMainPage.dart';
import 'model/hall.dart';
import 'summary_confirmation.dart';
import 'package:flutter/material.dart';
import 'main.dart'; // for Hall model
import 'date_time_picker.dart';

const customPink = Color(0xFFEFB8C8);

class ServiceCustomizationPage extends StatefulWidget {
  final Hall hall;
  final DateTime date;
  final String time;

  ServiceCustomizationPage({
    required this.hall,
    required this.date,
    required this.time,
  });

  @override
  _ServiceCustomizationPageState createState() =>
      _ServiceCustomizationPageState();
}

class _ServiceCustomizationPageState extends State<ServiceCustomizationPage> {
  late Map<String, double> services;
  Map<String, bool> selectedServices = {};

  double get totalPrice {
    double extras = 0.0;
    selectedServices.forEach((key, value) {
      if (value) extras += services[key]!;
    });
    return widget.hall.price + extras;
  }

  @override
  void initState() {
    super.initState();

    // Set realistic RM prices based on hall base price
    services = {
      "Catering": widget.hall.price * 0.5,        // ~50% of hall price
      "AV Equipment": widget.hall.price * 0.25,   // ~25% of hall price
      "Decoration": widget.hall.price * 0.2,      // ~20% of hall price
    };

    // Initialize selected services
    services.keys.forEach((service) {
      selectedServices[service] = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("Select Add-On Services"),backgroundColor: Colors.white,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: customPink ),
            onPressed: () => Navigator.pop(context),
          )),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: services.keys.map((service) {
                  return CheckboxListTile(
                    title: Text(" $service (RM${services[service]!.toStringAsFixed(2)})"),
                    value: selectedServices[service],
                    activeColor: customPink,
                    onChanged: (value) {
                      setState(() {
                        selectedServices[service] = value!;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: 10),
            Text("Total Price: RM${totalPrice.toStringAsFixed(2)}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SummaryConfirmationPage(
                      hall: widget.hall,
                      date: widget.date,
                      time: widget.time,
                      selectedServices: selectedServices,
                      totalPrice: totalPrice,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: customPink,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 50),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
              child: Text("Next: Summary & Confirmation"),

            )
          ],
        ),
      ),
    );
  }
}
