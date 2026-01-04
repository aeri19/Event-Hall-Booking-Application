import 'package:flutter/material.dart';
import 'admin_dashboard.dart';

class AdminLoginPage extends StatelessWidget {
  AdminLoginPage({super.key});

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MAJESTIC HALL',
          style: TextStyle(fontFamily: 'Lora', fontWeight: FontWeight.w700, fontSize: 24, letterSpacing: 1.5, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(image: AssetImage('assets/images/majestic_hall_bg.webp'), fit: BoxFit.cover),
            ),
            child: Container(color: Colors.black.withOpacity(0.6)),
          ),
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, spreadRadius: 3)],
                        border: Border.all(color: const Color(0xFFEFB8C8), width: 3),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const SizedBox(width: 40),
                              const Expanded(
                                child: Center(
                                  child: Text('ADMIN ACCESS', style: TextStyle(fontFamily: 'Lora', fontSize: 36, fontWeight: FontWeight.w900, color: Colors.black, letterSpacing: 2.0)),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Container(width: 40, height: 40, alignment: Alignment.center, child: const Icon(Icons.close, color: Color(0xFFEFB8C8), size: 28)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text('Restricted area - Administrator credentials required', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lora', fontSize: 16, color: Colors.grey.shade700, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 40),

                          // Username Field
                          const Align(alignment: Alignment.centerLeft, child: Text('Username', style: TextStyle(fontFamily: 'Lora', fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black))),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: usernameController,
                            decoration: InputDecoration(
                              hintText: 'Admin Username',
                              hintStyle: TextStyle(fontFamily: 'Lora', color: Colors.grey.shade500, fontSize: 16),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEFB8C8), width: 2)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEFB8C8), width: 2)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEFB8C8), width: 1)),
                              filled: true,
                              fillColor: const Color(0xFFEFB8C8).withOpacity(0.1),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                              prefixIcon: const Icon(Icons.person_outline, color: Color(0xFFEFB8C8), size: 24),
                            ),
                            style: const TextStyle(fontFamily: 'Lora', fontSize: 16, color: Colors.black, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 24),

                          // Password Field
                          const Align(alignment: Alignment.centerLeft, child: Text('Password', style: TextStyle(fontFamily: 'Lora', fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black))),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: 'Admin Password',
                              hintStyle: TextStyle(fontFamily: 'Lora', color: Colors.grey.shade500, fontSize: 16),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEFB8C8), width: 2)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEFB8C8), width: 2)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEFB8C8), width: 1)),
                              filled: true,
                              fillColor: const Color(0xFFEFB8C8).withOpacity(0.1),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                              prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFEFB8C8), size: 24),
                              suffixIcon: const Icon(Icons.visibility_outlined, color: Color(0xFFEFB8C8)),
                            ),
                            style: const TextStyle(fontFamily: 'Lora', fontSize: 16, color: Colors.black, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 40),

                          // Login Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                // Check for admin credentials
                                if (usernameController.text == "admin" && passwordController.text == "admin123") {
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => AdminDashboard()));
                                } else if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter username and password')));
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid admin credentials')));
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEFB8C8),
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 4,
                                shadowColor: const Color(0xFFEFB8C8).withOpacity(0.5),
                              ),
                              child: const Text('ACCESS ADMIN PANEL', style: TextStyle(fontFamily: 'Lora', fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Security Warning Box
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red.withOpacity(0.3), width: 1),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.security, color: Colors.red.shade700, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text('This area is strictly for authorized personnel only. Unauthorized access is prohibited.', style: TextStyle(fontFamily: 'Lora', fontSize: 14, color: Colors.red.shade700, fontWeight: FontWeight.w500)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}