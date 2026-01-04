import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; //major package for security and network
import 'BookingMainPage.dart';
import 'my_bookings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MAJESTIC HALL',
          style: TextStyle(
            fontFamily: 'Lora',
            fontWeight: FontWeight.w700,
            fontSize: 24,
            letterSpacing: 1.5,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.menu,
              size: 28,
              color: Colors.black,
            ),
            onPressed: () {
              _showMenuDialog(context);
            },
          ),
        ],
      ),
      extendBodyBehindAppBar: false,
      body: Stack(
        children: [
          // Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(
                  'https://media-api.xogrp.com/images/6f25ac35-950f-4440-9a40-7ced84ab62dd~rs_2304.1095.fit?quality=90',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Content with SingleChildScrollView for scrolling
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(29.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  const SizedBox(height: 8),

                  const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'WHERE DREAMS',
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                            letterSpacing: 1.5,
                          ),
                        ),
                        Text(
                          'COME TO LIFE',
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 95),

                  Center(
                    child: Text(
                      "Create unforgettable moments in\nour exquisite grand halls. Perfect\nfor wedding, birthday party, and\nconference events.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 18,
                        color: Colors.white,
                        height: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 60),

                  // Buttons Container
                  Column(
                    children: [
                      // Book Your Event Button - Now checks login status
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // Check if user is logged in
                            final user = FirebaseAuth.instance.currentUser; //security only registered only can make booking
                            if (user != null) {
                              // User is logged in - go to hall selection
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const BookingMainPage()),
                              );
                            } else {
                              // User not logged in - go to login page
                              Navigator.pushNamed(context, '/login');
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEFB8C8),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                          ),
                          child: const Text(
                            'BOOK YOUR EVENT',
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 50),

                      // Explore Venues Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/venues');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEFB8C8),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                          ),
                          child: const Text(
                            'EXPLORE VENUES',
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 120),

                  // Footer Section with better background
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85), // Changed to white with opacity
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Brand Info
                        Text(
                          'MAJESTIC HALL',
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFEFB8C8),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Creating unforgettable moments in the most exquisite event spaces since 2020.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontSize: 16,
                            color: Colors.black87, // Changed from grey to black for better readability
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Services Section
                        const Text(
                          'Services',
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87, // Added color for better contrast
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: const [
                            ServiceChip(text: 'Wedding Planning'),
                            ServiceChip(text: 'Corporate Events'),
                            ServiceChip(text: 'Catering Services'),
                            ServiceChip(text: 'Venue Decoration'),
                          ],
                        ),
                        const SizedBox(height: 40),

                        // Contact Section
                        const Text(
                          'Contact Us',
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87, // Added color for better contrast
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildContactItem(
                          icon: Icons.phone,
                          text: '+1 (555) 123 - 5677',
                        ),
                        _buildContactItem(
                          icon: Icons.email,
                          text: 'hello@majestichall.com',
                        ),
                        _buildContactItem(
                          icon: Icons.location_on,
                          text: '22, Bandar Baru Bangi, 43650 Selangor',
                        ),
                        const SizedBox(height: 40),


                        Center(
                          child: Text(
                            '© 2025 Majestic Hall. All rights reserved.',
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton(
                              onPressed: () {},
                              child: Text(
                                'Privacy Policy',
                                style: TextStyle(
                                  fontFamily: 'Lora',
                                  color: const Color(0xFFEFB8C8),
                                ),
                              ),
                            ),
                            Text(
                              '|',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              child: Text(
                                'Terms of Service',
                                style: TextStyle(
                                  fontFamily: 'Lora',
                                  color: const Color(0xFFEFB8C8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20), // Optional: Add some bottom spacing
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMenuDialog(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isLoggedIn = user != null;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 220,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Menu Items
                _buildMenuItem(
                  context,
                  icon: Icons.home,
                  text: 'HOME',
                  onTap: () {
                    Navigator.pop(dialogContext);
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.calendar_today,
                  text: 'BOOK NOW',
                  onTap: () {
                    Navigator.pop(dialogContext);
                    if (isLoggedIn) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BookingMainPage()),
                      );
                    } else {
                      Navigator.pushNamed(context, '/login');
                    }
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.meeting_room,
                  text: 'OUR HALLS',
                  onTap: () {
                    Navigator.pop(dialogContext);
                    Navigator.pushNamed(context, '/venues');
                  },
                ),

                const Divider(height: 1),

                // Show MY BOOKINGS if logged in
                if (isLoggedIn)
                  _buildMenuItem(
                    context,
                    icon: Icons.book,
                    text: 'MY BOOKINGS',
                    onTap: () {
                      Navigator.pop(dialogContext);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyBookingsPage()),
                      );
                    },
                  ),

                // User Section - changes based on login status
                if (isLoggedIn)
                  _buildMenuItem(
                    context,
                    icon: Icons.logout,
                    text: 'LOG OUT',
                    onTap: () async {
                      await FirebaseAuth.instance.signOut();
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar( // give notice when they log out
                        const SnackBar(content: Text('Logged out successfully')),
                      );
                    },
                  )
                else ...[
                  _buildMenuItem(
                    context,
                    icon: Icons.login,
                    text: 'LOG IN',
                    onTap: () {
                      Navigator.pop(dialogContext);
                      Navigator.pushNamed(context, '/login');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.person_add,
                    text: 'SIGN UP',
                    onTap: () {
                      Navigator.pop(dialogContext);
                      Navigator.pushNamed(context, '/signup');
                    },
                  ),
                ],

                const Divider(height: 1),

                _buildMenuItem(
                  context,
                  icon: Icons.admin_panel_settings,
                  text: 'ADMIN',
                  onTap: () {
                    Navigator.pop(dialogContext);
                    Navigator.pushNamed(context, '/admin');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItem(
      BuildContext context, {
        required IconData icon,
        required String text,
        required VoidCallback onTap,
      }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFFEFB8C8),
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              text,
              style: const TextStyle(
                fontFamily: 'Lora',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: const Color(0xFFEFB8C8),
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              fontFamily: 'Lora',
              fontSize: 16,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

// Service Chip Widget
class ServiceChip extends StatelessWidget {
  final String text;

  const ServiceChip({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEFB8C8).withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFEFB8C8).withOpacity(0.3),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Lora',
          fontSize: 14,
          color: const Color(0xFFEFB8C8), // Fixed color code
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}