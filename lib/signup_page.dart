import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'BookingMainPage.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _signup() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty || _confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in all fields')));
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }
    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password must be at least 6 characters')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // Save user to Firestore
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user?.uid).set({
        'name': _nameController.text,
        'email': _emailController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created successfully!')));
        // Navigate to hall selection page after signup
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const BookingMainPage()),
        );
      }
    } catch (e) {
      if (FirebaseAuth.instance.currentUser != null) {
        try {
          await FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).set({
            'name': _nameController.text,
            'email': _emailController.text.trim(),
            'createdAt': FieldValue.serverTimestamp(),
          });
        } catch (_) {}
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created successfully!')));
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const BookingMainPage()),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Signup failed. Try again.')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MAJESTIC HALL', style: TextStyle(fontFamily: 'Lora', fontWeight: FontWeight.w700, fontSize: 24, letterSpacing: 1.5, color: Colors.black)),
        backgroundColor: Colors.white, foregroundColor: Colors.black, centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        actions: [IconButton(icon: const Icon(Icons.menu, color: Colors.black), onPressed: () => _showMenuDialog(context))],
      ),
      body: Stack(
        children: [
          Container(decoration: const BoxDecoration(image: DecorationImage(image: AssetImage('assets/images/majestic_hall_bg.webp'), fit: BoxFit.cover))),
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  width: double.infinity, padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, spreadRadius: 2)], border: Border.all(color: const Color(0xFFEFB8C8), width: 2)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const SizedBox(width: 40),
                        const Expanded(child: Center(child: Text('CREATE ACCOUNT', style: TextStyle(fontFamily: 'Lora', fontSize: 28, fontWeight: FontWeight.w800, color: Colors.black, letterSpacing: 1.5)))),
                        GestureDetector(onTap: () => Navigator.pop(context), child: Container(width: 40, height: 40, alignment: Alignment.center, child: const Icon(Icons.close, color: Color(0xFFEFB8C8), size: 28))),
                      ]),
                      const SizedBox(height: 8),
                      const Center(child: Text('Sign up to start booking', style: TextStyle(fontFamily: 'Lora', fontSize: 16, color: Colors.grey))),
                      const SizedBox(height: 30),

                      const Text('Full Name', style: TextStyle(fontFamily: 'Lora', fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(controller: _nameController, decoration: _inputDecoration('Enter Your Full Name'), style: const TextStyle(fontFamily: 'Lora', color: Colors.black)),
                      const SizedBox(height: 20),

                      const Text('Email', style: TextStyle(fontFamily: 'Lora', fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: _inputDecoration('Enter Your Email'), style: const TextStyle(fontFamily: 'Lora', color: Colors.black)),
                      const SizedBox(height: 20),

                      const Text('Password', style: TextStyle(fontFamily: 'Lora', fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(controller: _passwordController, obscureText: true, decoration: _inputDecoration('Enter Your Password'), style: const TextStyle(fontFamily: 'Lora', color: Colors.black)),
                      const SizedBox(height: 20),

                      const Text('Confirm Password', style: TextStyle(fontFamily: 'Lora', fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(controller: _confirmPasswordController, obscureText: true, decoration: _inputDecoration('Confirm Your Password'), style: const TextStyle(fontFamily: 'Lora', color: Colors.black)),
                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _signup,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEFB8C8), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          child: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Text('SIGN UP', style: TextStyle(fontFamily: 'Lora', fontSize: 18, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(child: TextButton(onPressed: () => Navigator.pushNamed(context, '/login'), child: const Text('Already have account? Log In', style: TextStyle(fontFamily: 'Lora', fontSize: 16, color: Color(0xFFEFB8C8), fontWeight: FontWeight.w600)))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(hintText: hint, hintStyle: const TextStyle(fontFamily: 'Lora', color: Colors.grey), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEFB8C8))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEFB8C8), width: 2)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEFB8C8))), filled: true, fillColor: const Color(0xFFEFB8C8).withOpacity(0.1), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16));
  }

  void _showMenuDialog(BuildContext context) {
    showDialog(context: context, builder: (context) => Dialog(backgroundColor: Colors.transparent, child: Container(width: 200, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, spreadRadius: 2)]), child: Column(mainAxisSize: MainAxisSize.min, children: [
      _buildMenuItem(context, icon: Icons.home, text: 'HOME', onTap: () { Navigator.pop(context); Navigator.pop(context); }),
      _buildMenuItem(context, icon: Icons.calendar_today, text: 'BOOK NOW', onTap: () { Navigator.pop(context); Navigator.pushNamed(context, '/booking'); }),
      _buildMenuItem(context, icon: Icons.meeting_room, text: 'OUR HALLS', onTap: () { Navigator.pop(context); Navigator.pushNamed(context, '/venues'); }),
      const Divider(height: 1),
      _buildMenuItem(context, icon: Icons.login, text: 'LOG IN', onTap: () { Navigator.pop(context); Navigator.pushNamed(context, '/login'); }),
      _buildMenuItem(context, icon: Icons.person_add, text: 'SIGN UP', onTap: () => Navigator.pop(context)),
    ]))));
  }

  Widget _buildMenuItem(BuildContext context, {required IconData icon, required String text, required VoidCallback onTap}) {
    return InkWell(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16), child: Row(children: [Icon(icon, color: const Color(0xFFEFB8C8), size: 20), const SizedBox(width: 12), Text(text, style: const TextStyle(fontFamily: 'Lora', fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black))])));
  }
}