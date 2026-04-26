import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_tour_flutter/services/auth_service.dart';
import 'package:smart_tour_flutter/services/firestore_service.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class MyBookingScreen extends StatelessWidget {
  const MyBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final firestoreService = Provider.of<FirestoreService>(context);
    final user = authService.currentUser;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Travels'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
            ],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
          ),
        ),
        body: user == null
            ? const Center(child: Text('Please log in to see bookings'))
            : StreamBuilder<List<Map<String, dynamic>>>(
                stream: firestoreService.getMyBookings(user.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  final allBookings = snapshot.data ?? [];
                  final now = DateTime.now();

                  final upcoming = allBookings.where((b) => 
                    b['bookingStatus'] == 'confirmed' && 
                    DateTime.parse(b['selectedTripDate']).isAfter(now)
                  ).toList();

                  final completed = allBookings.where((b) => 
                    b['bookingStatus'] == 'completed' || 
                    (b['bookingStatus'] == 'confirmed' && DateTime.parse(b['selectedTripDate']).isBefore(now))
                  ).toList();

                  final cancelled = allBookings.where((b) => 
                    b['bookingStatus'] == 'cancelled'
                  ).toList();

                  return TabBarView(
                    children: [
                      _buildBookingList(context, upcoming, firestoreService, canCancel: true),
                      _buildBookingList(context, completed, firestoreService),
                      _buildBookingList(context, cancelled, firestoreService),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildBookingList(BuildContext context, List<Map<String, dynamic>> bookings, FirestoreService service, {bool canCancel = false}) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.luggage_outlined, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text('No bookings found', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final b = bookings[index];
        final date = DateTime.parse(b['selectedTripDate']);
        
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        b['tripTitle'],
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    _buildStatusChip(b['bookingStatus']),
                  ],
                ),
                const Divider(height: 24),
                _infoRow(Icons.location_on_outlined, b['destination']),
                _infoRow(Icons.calendar_month_outlined, DateFormat('dd MMM yyyy').format(date)),
                _infoRow(Icons.people_outline, '${b['travelersCount']} Travelers'),
                _infoRow(Icons.payments_outlined, 'Total Paid: ₹${b['totalAmount'].toInt()}'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openMap(b['destination']),
                        icon: const Icon(Icons.map, size: 18),
                        label: const Text('View Map'),
                      ),
                    ),
                    if (canCancel) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _confirmCancel(context, b['id'], service),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red[50]),
                          child: const Text('Cancel', style: TextStyle(color: Colors.red)),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.blueGrey),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'confirmed': color = Colors.green; break;
      case 'completed': color = Colors.blue; break;
      case 'cancelled': color = Colors.red; break;
      default: color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Future<void> _openMap(String destination) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(destination)}');
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  void _confirmCancel(BuildContext context, String id, FirestoreService service) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text('Are you sure you want to cancel this trip? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('No, Keep It')),
          TextButton(
            onPressed: () {
              service.updateBookingStatus(id, 'cancelled');
              Navigator.pop(context);
            },
            child: const Text('Yes, Cancel', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
