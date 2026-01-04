import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const customPink = Color(0xFFEFB8C8);

// ================= MODEL =================
class Booking {
  final String id;
  final String visibleId;
  final String hall;
  final String user;
  final DateTime date;
  String status;
  final String paymentStatus;

  Booking({
    required this.id,
    required this.visibleId,
    required this.hall,
    required this.user,
    required this.date,
    required this.status,
    required this.paymentStatus,
  });
}

// ================= ALL BOOKINGS =================
class AllBookings extends StatefulWidget {
  const AllBookings({super.key});

  @override
  State<AllBookings> createState() => _AllBookingsState();
}

class _AllBookingsState extends State<AllBookings> {
  List<String> selectedStatuses = ["Upcoming"];
  String? selectedHall;
  DateTime? fromDate;
  DateTime? toDate;
  List<Booking> allBookings = [];

  List<Booking> get filteredBookings {
    return allBookings.where((b) {
      final statusMatch = selectedStatuses.isEmpty || selectedStatuses.contains(b.status);
      final hallMatch = selectedHall == null || b.hall == selectedHall;
      final fromMatch = fromDate == null || !b.date.isBefore(fromDate!);
      final toMatch = toDate == null || !b.date.isAfter(toDate!);
      return statusMatch && hallMatch && fromMatch && toMatch;
    }).toList();
  }

  Color statusColor(String s) {
    if (s == "Confirmed") return Colors.green;
    if (s == "Cancelled") return Colors.red;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Bookings"),
        leading: const BackButton(color: customPink),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('bookings').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: customPink));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No bookings yet"));
          }

          // Convert Firebase docs to Booking model
          allBookings = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;

            DateTime parsedDate = DateTime.now();
            if (data['date'] != null) {
              try {
                final parts = data['date'].toString().split('/');
                if (parts.length == 3) {
                  parsedDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
                }
              } catch (e) {
                parsedDate = DateTime.now();
              }
            }

            return Booking(
              id: doc.id,
              visibleId: doc.id.substring(0, 6).toUpperCase(),
              hall: data['hallName'] ?? 'Unknown Hall',
              user: data['userEmail'] ?? 'Guest User',
              date: parsedDate,
              status: data['status'] ?? 'Upcoming',
              paymentStatus: 'Paid',
            );
          }).toList();

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: "Search Bookings",
                    prefixIcon: const Icon(Icons.search, color: customPink),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _chip(fromDate == null ? "Date" : _formatDate(fromDate!), () => _pickDate(true)),
                    const SizedBox(width: 8),
                    _chip(toDate == null ? "To" : _formatDate(toDate!), () => _pickDate(false)),
                    const Spacer(),
                    _filterButton(() async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FiltersScreen(selectedStatuses: selectedStatuses, selectedHall: selectedHall),
                        ),
                      );
                      if (result != null && result is Map) {
                        setState(() {
                          selectedStatuses = List<String>.from(result['statuses'] ?? []);
                          selectedHall = result['hall'] as String?;
                        });
                        _showAppliedDialog(context);
                      }
                    })
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredBookings.length,
                    itemBuilder: (_, i) {
                      final b = filteredBookings[i];
                      return GestureDetector(
                        onTap: () => _showBookingDialog(b),
                        child: _bookingCard(b),
                      );
                    },
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _filterButton(VoidCallback onTap) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 120),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: const Color(0xFFEFB8C8),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEFB8C8), width: 1),
          ),
          alignment: Alignment.center,
          child: const Text("Filter", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w400)),
        ),
      ),
    );
  }

  Widget _bookingCard(Booking b) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.05), blurRadius: 6)],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Booking #${b.visibleId}", style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(b.hall),
                Text(b.user, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor(b.status).withOpacity(.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(b.status, style: TextStyle(color: statusColor(b.status), fontSize: 12)),
              ),
              const SizedBox(height: 6),
              Text(_formatDate(b.date), style: const TextStyle(fontSize: 12)),
            ],
          )
        ],
      ),
    );
  }

  // ================= DIALOG =================
  void _showBookingDialog(Booking b) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Booking #${b.visibleId}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 6),
              Text(b.hall),
              const SizedBox(height: 2),
              Text(b.user),
              const SizedBox(height: 22),
              _outlinedField("Booking Payment :", "RM 1,000"),
              const SizedBox(height: 14),
              _outlinedField("Payment status :", b.paymentStatus),
              const SizedBox(height: 14),
              _outlinedField("Date Of Event :", _formatDate(b.date)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
                      onPressed: () {
                        Navigator.pop(context);
                        _confirmCancel(b);
                      },
                      child: const Text("Cancel Booking", style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
                      onPressed: () {
                        Navigator.pop(context);
                        _confirmProceed(b);
                      },
                      child: const Text("Proceed", style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _outlinedField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(12)),
          child: Text(value, style: const TextStyle(color: Colors.grey, fontSize: 16)),
        ),
      ],
    );
  }

  // ---------------- PROCEED FLOW ----------------
  void _confirmProceed(Booking b) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Booking #${b.visibleId}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 10),
              Text(b.hall, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 6),
              Text(b.user, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 18),
              const Text("Are you sure you want to\nproceed this booking?", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
                  onPressed: () async {
                    setState(() {
                      b.status = "Confirmed";
                      if (!selectedStatuses.contains("Confirmed")) selectedStatuses.add("Confirmed");
                    });
                    // Update in Firebase
                    await FirebaseFirestore.instance.collection('bookings').doc(b.id).update({'status': 'Confirmed'});
                    Navigator.pop(context);
                    _proceedSuccess();
                  },
                  child: const Text("Yes, Proceed", style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel", style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _proceedSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Proceed Booking", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 14),
              const Text("Booking has been proceed\nsuccessfully.", textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              SizedBox(
                width: 120,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 10)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK", style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- CANCEL FLOW ----------------
  void _confirmCancel(Booking b) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Booking #${b.visibleId}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 10),
              Text(b.hall, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 6),
              Text(b.user, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 18),
              const Text("Are you sure you want to\ncancel this hall?", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
                  onPressed: () async {
                    setState(() => b.status = "Cancelled");
                    if (!selectedStatuses.contains("Cancelled")) selectedStatuses.add("Cancelled");
                    // Update in Firebase
                    await FirebaseFirestore.instance.collection('bookings').doc(b.id).update({'status': 'Cancelled'});
                    Navigator.pop(context);
                    _cancelSuccess();
                  },
                  child: const Text("Yes, Cancel", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("No, Keep The Booking", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _cancelSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Hall Cancel", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 14),
              const Text("Your Hall has been cancel\nsuccessfully.", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 24),
              SizedBox(
                width: 120,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 10)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            colorScheme: ColorScheme.light(
              primary: customPink,       // header background & selected date
              onPrimary: Colors.white,   // header text & selected date text
              surface: Colors.white,     // calendar background
              onSurface: Colors.black,   // date color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: customPink, // CANCEL/OK buttons
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    setState(() => isFrom ? fromDate = picked : toDate = picked);
  }

  String _formatDate(DateTime d) => "${d.day}/${d.month}/${d.year}";

  Widget _chip(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(10)),
        child: Row(children: [Text(text), const SizedBox(width: 4), const Icon(Icons.keyboard_arrow_down, size: 18)]),
      ),
    );
  }

  void _showAppliedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Filters Applied !", textAlign: TextAlign.center),
        content: const Text("Your Filters has been applied successfully.", textAlign: TextAlign.center),
        actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: customPink, foregroundColor: Colors.white), onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
    );
  }
}

// ================= FILTERS SCREEN =================
class FiltersScreen extends StatefulWidget {
  final List<String> selectedStatuses;
  final String? selectedHall;
  const FiltersScreen({super.key, required this.selectedStatuses, this.selectedHall});
  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  late List<String> statuses;
  String? hall;
  final halls = ["Skyview Hall", "Garden Hall", "Grand Ballroom"];

  @override
  void initState() {
    super.initState();
    statuses = List.from(widget.selectedStatuses);
    hall = widget.selectedHall;
  }

  void toggle(String s) => setState(() => statuses.contains(s) ? statuses.remove(s) : statuses.add(s));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Filters"), leading: const BackButton(color: customPink)),
      body: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Hall", style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButtonFormField<String>(value: hall, hint: const Text("Select Hall"), items: halls.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(), onChanged: (v) => setState(() => hall = v)),
          const SizedBox(height: 20),
          const Text("Status", style: TextStyle(fontWeight: FontWeight.bold)),
          _check("Upcoming"),
          _check("Confirmed"),
          _check("Cancelled"),
          const Spacer(),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => setState(() { statuses.clear(); hall = null; }), child: const Text("Reset"))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: customPink), onPressed: () => Navigator.pop(context, {'statuses': statuses, 'hall': hall}), child: const Text("Apply Filters"))),
          ])
        ]),
      ),
    );
  }

  Widget _check(String s) => CheckboxListTile(value: statuses.contains(s), onChanged: (_) => toggle(s), title: Text(s), controlAffinity: ListTileControlAffinity.leading, activeColor: customPink);
}