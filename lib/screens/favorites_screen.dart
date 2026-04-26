import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_tour_flutter/models/travel_package.dart';
import 'package:smart_tour_flutter/services/auth_service.dart';
import 'package:smart_tour_flutter/services/firestore_service.dart';
import 'package:smart_tour_flutter/widgets/package_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final firestoreService = Provider.of<FirestoreService>(context);
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
      ),
      body: user == null
          ? const Center(child: Text('Please log in to see favorites'))
          : StreamBuilder<List<String>>(
              stream: firestoreService.getFavoriteIds(user.uid),
              builder: (context, favSnapshot) {
                if (favSnapshot.hasError) return Center(child: Text('Error: ${favSnapshot.error}'));
                if (favSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final favIds = favSnapshot.data ?? [];

                if (favIds.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No favorites yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                      ],
                    ),
                  );
                }

                return StreamBuilder<List<TravelPackage>>(
                  stream: firestoreService.getAllTrips(),
                  builder: (context, tripsSnapshot) {
                    if (!tripsSnapshot.hasData) return const Center(child: CircularProgressIndicator());
                    
                    final allTrips = tripsSnapshot.data!;
                    final favTrips = allTrips.where((trip) => favIds.contains(trip.id)).toList();

                    if (favTrips.isEmpty) {
                      return const Center(child: Text('Your favorite trips are no longer available.'));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: favTrips.length,
                      itemBuilder: (context, index) {
                        final trip = favTrips[index];
                        return Stack(
                          children: [
                            PackageCard(
                              package: trip,
                              onTap: () => Navigator.pushNamed(context, '/details', arguments: trip),
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: IconButton(
                                icon: const Icon(Icons.favorite, color: Colors.red, size: 30),
                                onPressed: () => firestoreService.toggleFavorite(user.uid, trip.id),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}
