
import 'package:flutter/material.dart';
const customPink = Color(0xFFEFB8C8);


class AddUser extends StatelessWidget {
  const AddUser({super.key});


  @override
  Widget build(BuildContext context) {
    final TextEditingController nameController = TextEditingController();


    Widget inputField(String hint, {TextEditingController? controller}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      );
    }


    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Users"),
        backgroundColor: customPink,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 120,
                height: 80,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black45),
                ),
                child: const Center(child: Text("+")),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "User profile",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),


            /// ONLY THIS FIELD IS CONTROLLED
            inputField("Name", controller: nameController),
            inputField("Date Booking"),
            inputField("Hall Booking"),
            inputField("Payment Status"),


            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: customPink,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: customPink,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (nameController.text.isEmpty) return;


                      showDialog(
                        context: context,
                        builder: (_) => UserAddedDialog(
                          userName: nameController.text,
                        ),
                      );
                    },
                    child: const Text("Add Users"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


class UserAddedDialog extends StatelessWidget {
  final String userName;


  const UserAddedDialog({super.key, required this.userName});


  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "User Added",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              "User profile has been added successfully.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: customPink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              ),
              onPressed: () {
                Navigator.pop(context); // close dialog
                Navigator.pop(context, userName); // return to ManageUsers
              },
              child: const Text("OK"),
            )
          ],
        ),
      ),
    );
  }
}

