import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_tour_flutter/services/auth_service.dart';
import 'package:smart_tour_flutter/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final firestoreService = Provider.of<FirestoreService>(context);
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: user == null
          ? const Center(child: Text('Not logged in'))
          : StreamBuilder<DocumentSnapshot>(
              stream: firestoreService.getUserData(user.uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text('Error loading profile'));
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

                final userData = snapshot.data?.data() as Map<String, dynamic>?;

                return Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 50,
                        child: Icon(Icons.person, size: 50),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        userData?['name'] ?? 'Guest User',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      Text(userData?['email'] ?? user.email ?? ''),
                      const Divider(height: 40),
                      ListTile(
                        leading: const Icon(Icons.favorite),
                        title: const Text('My Favorites'),
                        onTap: () => Navigator.pushNamed(context, '/favorites'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.history),
                        title: const Text('Travel History'),
                        onTap: () => Navigator.pushNamed(context, '/mybookings'),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          onPressed: () async {
                            await authService.signOut();
                            if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
                          },
                          child: const Text('Logout'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
