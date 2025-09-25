import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';

class UserHomePage extends StatefulWidget {
  final String panchayath;
  const UserHomePage({super.key, required this.panchayath});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  int _selectedIndex = 0;

  // For drawer taps
  void _onDrawerItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.of(context).pop(); // Close the drawer
  }

  // For bottom navigation taps
  void _onBottomNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  Widget _buildProfile() {
    final profilesRef = FirebaseFirestore.instance
        .collection('panchayathProfiles')
        .doc(widget.panchayath);

    return FutureBuilder<DocumentSnapshot>(
      future: profilesRef.get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        if (!snapshot.data!.exists) {
          return Center(
            child: Text(
              'No profile found',
              style: GoogleFonts.poppins(fontSize: 18, color: Colors.white),
            ),
          );
        }

        final data = snapshot.data!['profileData'];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 6,
            color: Colors.white.withOpacity(0.9),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.account_balance, color: Colors.teal[700]),
                      const SizedBox(width: 10),
                      Text(
                        widget.panchayath,
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal[800],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Divider(color: Colors.teal[200], thickness: 1.5),
                  const SizedBox(height: 20),
                  Text(
                    data.toString(),
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Icon(
                      Icons.description,
                      size: 40,
                      color: Colors.teal[300],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnnouncements() {
    return Center(
      child: Text(
        'No announcements yet',
        style: GoogleFonts.poppins(fontSize: 18, color: Colors.white),
      ),
    );
  }

  Widget _buildContact() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.contact_mail, size: 60, color: Colors.white),
          const SizedBox(height: 20),
          Text(
            'Contact Panchayath Office',
            style: GoogleFonts.poppins(fontSize: 20, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            'Phone: +91-1234567890\nEmail: office@panchayath.com',
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(fontSize: 16, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      _buildProfile(),
      _buildAnnouncements(),
      _buildContact(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Panchayath App',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal[700],
        centerTitle: true,
        elevation: 4,
      ),
      drawer: Drawer(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00B4DB), Color(0xFF0083B0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: Colors.transparent),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.account_circle,
                        size: 40,
                        color: Colors.teal[700],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.panchayath,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Welcome!',
                      style: GoogleFonts.roboto(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.account_balance, color: Colors.white),
                title: const Text(
                  'Profile',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => _onDrawerItemTapped(0),
              ),
              ListTile(
                leading: const Icon(Icons.announcement, color: Colors.white),
                title: const Text(
                  'Announcements',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => _onDrawerItemTapped(1),
              ),
              ListTile(
                leading: const Icon(Icons.contact_mail, color: Colors.white),
                title: const Text(
                  'Contact',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => _onDrawerItemTapped(2),
              ),
              const Divider(color: Colors.white54),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: _logout,
              ),
            ],
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF00B4DB), Color(0xFF0083B0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.teal[700],
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.teal[100],
        currentIndex: _selectedIndex,
        onTap: _onBottomNavTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.announcement),
            label: 'Announcements',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.contact_mail),
            label: 'Contact',
          ),
        ],
      ),
    );
  }
}
