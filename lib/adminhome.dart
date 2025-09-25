import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:new_flutter/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});
  @override
  _AdminHomePageState createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final usersRef = FirebaseFirestore.instance.collection('reg');
  final profilesRef = FirebaseFirestore.instance.collection(
    'panchayathProfiles',
  );
  void _signOut() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
      (route) => false,
    );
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

  final _emailController = TextEditingController();
  String selectedPanchayath = 'Panchayath A';

  final _profileController = TextEditingController();
  String selectedProfilePanchayath = 'Panchayath A';

  final panchayathList = ['Panchayath A', 'Panchayath B', 'Panchayath C'];

  int _selectedIndex = 0; // BottomNavigationBar index

  // ------------------ ADD USER ------------------
  void _addUser() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    final password = 'password123'; // default password

    try {
      final newUser = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      await usersRef.doc(newUser.user!.uid).set({
        'email': email,
        'role': 'user',
        'assignedPanchayath': selectedPanchayath,
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User added successfully')));
      _emailController.clear();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // ------------------ ADD / UPDATE PROFILE ------------------
  void _addOrUpdateProfile({String? existingDocId}) async {
    final data = _profileController.text.trim();
    if (data.isEmpty) return;

    final docId = existingDocId ?? selectedProfilePanchayath;

    await profilesRef.doc(docId).set({'profileData': data});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existingDocId == null ? 'Profile Added' : 'Profile Updated',
        ),
      ),
    );
    _profileController.clear();
  }

  // ------------------ DELETE PROFILE ------------------
  void _deleteProfile(String docId) async {
    await profilesRef.doc(docId).delete();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profile Deleted')));
  }

  // ------------------ CHANGE USER PANCHAYATH ------------------
  void _changeUserPanchayath(String userId, String newPanchayath) async {
    await usersRef.doc(userId).update({'assignedPanchayath': newPanchayath});
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('User Panchayath updated')));
  }

  // ------------------ WIDGETS FOR PAGES ------------------
  Widget _usersPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add New User Card
          Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Colors.teal[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add New User',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            hintText: 'User Email',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      DropdownButton<String>(
                        value: selectedPanchayath,
                        items:
                            panchayathList
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p,
                                    child: Text(p),
                                  ),
                                )
                                .toList(),
                        onChanged:
                            (v) => setState(() => selectedPanchayath = v!),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: _addUser,
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Users',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          StreamBuilder<QuerySnapshot>(
            stream: usersRef.where('role', isEqualTo: 'user').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const CircularProgressIndicator();
              final users = snapshot.data!.docs;
              return Column(
                children:
                    users.map((user) {
                      final userData =
                          user.data() as Map<String, dynamic>?; // safe cast
                      return Card(
                        child: ListTile(
                          title: Text(userData?['email'] ?? 'No Email'),
                          subtitle: Text(
                            'Panchayath: ${userData?['assignedPanchayath'] ?? 'N/A'}',
                          ),
                          trailing: DropdownButton<String>(
                            value:
                                userData?['assignedPanchayath'] ??
                                panchayathList[0],
                            items:
                                panchayathList
                                    .map(
                                      (p) => DropdownMenuItem(
                                        value: p,
                                        child: Text(p),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (newPanchayath) {
                              if (newPanchayath != null) {
                                _changeUserPanchayath(user.id, newPanchayath);
                              }
                            },
                          ),
                        ),
                      );
                    }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _profilesPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add/Edit Profile Card
          Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Colors.blue[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add / Edit Panchayath Profile',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _profileController,
                          decoration: const InputDecoration(
                            hintText: 'Profile Data',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      DropdownButton<String>(
                        value: selectedProfilePanchayath,
                        items:
                            panchayathList
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p,
                                    child: Text(p),
                                  ),
                                )
                                .toList(),
                        onChanged:
                            (v) =>
                                setState(() => selectedProfilePanchayath = v!),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () => _addOrUpdateProfile(),
                        child: const Text('Add/Update'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Panchayath Profiles',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          StreamBuilder<QuerySnapshot>(
            stream: profilesRef.snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const CircularProgressIndicator();
              final profiles = snapshot.data!.docs;
              return Column(
                children:
                    profiles.map((doc) {
                      final profileData = doc.data() as Map<String, dynamic>?;
                      return Card(
                        child: ListTile(
                          title: Text(doc.id),
                          subtitle: Text(
                            profileData?['profileData']?.toString() ??
                                'No Data',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.orange,
                                ),
                                onPressed: () {
                                  _profileController.text =
                                      profileData?['profileData']?.toString() ??
                                      '';
                                  selectedProfilePanchayath = doc.id;
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _deleteProfile(doc.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // ------------------ DRAWER ------------------
  Drawer _buildDrawer() {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.teal),
            child: Text(
              'Admin Menu',
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Users'),
            onTap: () {
              setState(() => _selectedIndex = 0);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Profiles'),
            onTap: () {
              setState(() => _selectedIndex = 1);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.teal[700],
      ),
      drawer: _buildDrawer(),
      body: _selectedIndex == 0 ? _usersPage() : _profilesPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Users'),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Profiles',
          ),
        ],
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
