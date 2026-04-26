import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_tour_flutter/models/travel_package.dart';
import 'package:smart_tour_flutter/services/auth_service.dart';
import 'package:smart_tour_flutter/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context);
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Restore Sample Trips',
            onPressed: () async {
              await firestoreService.seedInitialTrips();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sample Trips Restored!')));
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Real-time Analytics', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildDynamicStat(
                  stream: FirebaseFirestore.instance.collection('users').snapshots(),
                  label: 'Total Users',
                  icon: Icons.people,
                  color: Colors.blue,
                ),
                _buildDynamicStat(
                  stream: FirebaseFirestore.instance.collection('bookings').snapshots(),
                  label: 'Bookings',
                  icon: Icons.book_online,
                  color: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildDynamicStat(
                  stream: FirebaseFirestore.instance.collection('trips').snapshots(),
                  label: 'Active Trips',
                  icon: Icons.map,
                  color: Colors.orange,
                ),
                _buildRevenueStat(
                  stream: FirebaseFirestore.instance.collection('bookings').snapshots(),
                  label: 'Revenue',
                  icon: Icons.attach_money,
                  color: Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text('Management Controls', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildManagementTile(context, 'Add New Trip', 'Post a new travel package', Icons.add_location_alt, () => _showAddTripDialog(context)),
            _buildManagementTile(context, 'Manage All Trips', 'View details, Edit or Delete trips', Icons.edit_location_alt, () => _showManageTripsSheet(context)),
            _buildManagementTile(context, 'View All Bookings', 'Manage user bookings and status', Icons.list_alt, () => _showBookingsSheet(context)),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicStat({required Stream<QuerySnapshot> stream, required String label, required IconData icon, required Color color}) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        String value = snapshot.hasData ? snapshot.data!.docs.length.toString() : '...';
        return Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
              child: Column(
                children: [
                  Icon(icon, color: color, size: 30),
                  const SizedBox(height: 8),
                  Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRevenueStat({required Stream<QuerySnapshot> stream, required String label, required IconData icon, required Color color}) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        double total = 0;
        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            if (data['bookingStatus'] != 'cancelled') {
              total += (data['totalAmount'] ?? 0).toDouble();
            }
          }
        }
        String value = snapshot.hasData ? '₹${(total / 1000).toStringAsFixed(1)}K' : '...';
        return Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
              child: Column(
                children: [
                  Icon(icon, color: color, size: 30),
                  const SizedBox(height: 8),
                  Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildManagementTile(BuildContext context, String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.blue.withOpacity(0.1), child: Icon(icon, color: Colors.blue)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  void _showAddTripDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => const TripFormSheet(),
    );
  }

  void _showManageTripsSheet(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => StreamBuilder<List<TravelPackage>>(
            stream: firestoreService.getAllTrips(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final trips = snapshot.data!;
              return ListView.builder(
                controller: scrollController,
                itemCount: trips.length,
                itemBuilder: (context, index) {
                  final trip = trips[index];
                  return ExpansionTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(trip.imageUrl, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image)),
                    ),
                    title: Text(trip.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Price: ₹${trip.pricePerPerson.toInt()}'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Destination: ${trip.destination}'),
                            Text('Type: ${trip.tripType} | ${trip.category}'),
                            Text('Slots: ${trip.availableSlots}'),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  icon: const Icon(Icons.edit),
                                  label: const Text('Edit'),
                                  onPressed: () {
                                    Navigator.pop(context);
                                    showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => TripFormSheet(existingTrip: trip));
                                  },
                                ),
                                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => firestoreService.deleteTrip(trip.id)),
                              ],
                            )
                          ],
                        ),
                      )
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showBookingsSheet(BuildContext context) {
     final firestoreService = Provider.of<FirestoreService>(context, listen: false);
     showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => StreamBuilder<List<Map<String, dynamic>>>(
            stream: firestoreService.getAllBookings(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final bookings = snapshot.data!;
              return ListView.builder(
                controller: scrollController,
                itemCount: bookings.length,
                itemBuilder: (context, index) {
                  final b = bookings[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ExpansionTile(
                      title: Text(b['tripTitle'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Status: ${b['bookingStatus']}'),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Traveler: ${b['travelerName']} (${b['phone']})'),
                              Text('Date: ${b['selectedTripDate'].split('T')[0]}'),
                              Text('Travelers: ${b['travelersCount']} | Total: ₹${b['totalAmount']}'),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  ElevatedButton(
                                    onPressed: () => firestoreService.updateBookingStatus(b['id'], 'confirmed'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                    child: const Text('Confirm'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => firestoreService.updateBookingStatus(b['id'], 'completed'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                                    child: const Text('Complete'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => firestoreService.updateBookingStatus(b['id'], 'cancelled'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                    child: const Text('Cancel'),
                                  ),
                                ],
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class TripFormSheet extends StatefulWidget {
  final TravelPackage? existingTrip;
  const TripFormSheet({super.key, this.existingTrip});

  @override
  State<TripFormSheet> createState() => _TripFormSheetState();
}

class _TripFormSheetState extends State<TripFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _destController;
  late TextEditingController _priceController;
  late TextEditingController _descController;
  late TextEditingController _imgUrlController;
  late TextEditingController _slotsController;
  late String _category;
  late String _tripType;
  late DateTime _startDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existingTrip?.title);
    _destController = TextEditingController(text: widget.existingTrip?.destination);
    _priceController = TextEditingController(text: widget.existingTrip?.pricePerPerson.toString());
    _descController = TextEditingController(text: widget.existingTrip?.description);
    _imgUrlController = TextEditingController(text: widget.existingTrip?.imageUrl);
    _slotsController = TextEditingController(text: widget.existingTrip?.availableSlots.toString() ?? '20');
    _category = widget.existingTrip?.category ?? 'Adventure';
    _tripType = widget.existingTrip?.tripType ?? 'Domestic';
    _startDate = widget.existingTrip?.availableStartDate ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text(widget.existingTrip == null ? 'Post New Trip' : 'Edit Trip', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 25),
                TextFormField(controller: _imgUrlController, decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder())),
                const SizedBox(height: 15),
                TextFormField(controller: _titleController, decoration: const InputDecoration(labelText: 'Trip Title', border: OutlineInputBorder())),
                const SizedBox(height: 15),
                TextFormField(controller: _destController, decoration: const InputDecoration(labelText: 'City Name', border: OutlineInputBorder())),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(child: DropdownButtonFormField<String>(
                      value: _category,
                      items: ['Adventure', 'Beach', 'Hill Station', 'Religious', 'Family', 'Luxury'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() => _category = v!),
                      decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                    )),
                    const SizedBox(width: 10),
                    Expanded(child: DropdownButtonFormField<String>(
                      value: _tripType,
                      items: ['Domestic', 'International'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() => _tripType = v!),
                      decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
                    )),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(child: TextFormField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                    const SizedBox(width: 10),
                    Expanded(child: TextFormField(controller: _slotsController, decoration: const InputDecoration(labelText: 'Slots', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 15),
                TextFormField(controller: _descController, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()), maxLines: 2),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final trip = TravelPackage(
                        id: widget.existingTrip?.id ?? '',
                        title: _titleController.text,
                        destination: _destController.text,
                        category: _category,
                        tripType: _tripType,
                        imageUrl: _imgUrlController.text,
                        description: _descController.text,
                        hotelName: widget.existingTrip?.hotelName ?? 'Luxury Stay',
                        hotelRating: widget.existingTrip?.hotelRating ?? 4.5,
                        transportMode: widget.existingTrip?.transportMode ?? 'Bus/Flight',
                        duration: 4,
                        pricePerPerson: double.parse(_priceController.text),
                        availableStartDate: _startDate,
                        availableEndDate: _startDate.add(const Duration(days: 30)),
                        availableSlots: int.parse(_slotsController.text),
                        itinerary: widget.existingTrip?.itinerary ?? ['Day 1: Arrival', 'Day 2: Sightseeing', 'Day 3: Departure'],
                        inclusions: ['Breakfast'], exclusions: ['Lunch'], mapQuery: _destController.text,
                      );
                      if (widget.existingTrip == null) {
                        Provider.of<FirestoreService>(context, listen: false).addTrip(trip);
                      } else {
                        Provider.of<FirestoreService>(context, listen: false).updateTrip(trip);
                      }
                      Navigator.pop(context);
                    }
                  },
                  child: Text(widget.existingTrip == null ? 'POST TRIP' : 'UPDATE TRIP'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
