import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_tour_flutter/models/travel_package.dart';
import 'package:smart_tour_flutter/services/auth_service.dart';
import 'package:smart_tour_flutter/services/firestore_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PackageDetailsScreen extends StatefulWidget {
  const PackageDetailsScreen({super.key});

  @override
  State<PackageDetailsScreen> createState() => _PackageDetailsScreenState();
}

class _PackageDetailsScreenState extends State<PackageDetailsScreen> {
  TravelPackage? package;
  final TextEditingController _reviewController = TextEditingController();
  int _rating = 5;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    package = ModalRoute.of(context)?.settings.arguments as TravelPackage?;
  }

  Future<void> _openMap() async {
    if (package == null) return;
    final query = Uri.encodeComponent(package!.mapQuery.isNotEmpty ? package!.mapQuery : package!.destination);
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open maps')));
    }
  }

  void _showPhotoPreview(String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.network(url, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Destination Photo Preview (Pinch to Zoom)',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (package == null) return const Scaffold(body: Center(child: Text('No package selected')));
    final firestoreService = Provider.of<FirestoreService>(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(package!.title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(blurRadius: 10, color: Colors.black)])),
              background: GestureDetector(
                onTap: () => _showPhotoPreview(package!.imageUrl),
                child: Image.network(package!.imageUrl, fit: BoxFit.cover),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                        child: Text(package!.category, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          Text(' ${package!.hotelRating} Hotel Rating', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Destination: ${package!.destination}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text('Price: ₹${package!.pricePerPerson.toInt()} / person', style: const TextStyle(fontSize: 22, color: Colors.green, fontWeight: FontWeight.bold)),
                  const Divider(height: 40),
                  
                  _buildSectionTitle('About the Trip'),
                  Text(package!.description, style: const TextStyle(fontSize: 16, height: 1.5)),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Travel Details'),
                  _detailItem(Icons.hotel, 'Accommodation', package!.hotelName),
                  _detailItem(Icons.directions_bus, 'Transport', package!.transportMode),
                  _detailItem(Icons.timer, 'Duration', '${package!.duration} Days'),
                  _detailItem(Icons.people, 'Slots Available', '${package!.availableSlots}'),
                  _detailItem(Icons.calendar_month, 'Availability', 
                    '${package!.availableStartDate.day}/${package!.availableStartDate.month} to ${package!.availableEndDate.day}/${package!.availableEndDate.month}'),

                  const Divider(height: 40),
                  _buildSectionTitle('Itinerary'),
                  ...package!.itinerary.map((day) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_outline, size: 20, color: Colors.blue),
                        const SizedBox(width: 10),
                        Expanded(child: Text(day, style: const TextStyle(fontSize: 15))),
                      ],
                    ),
                  )),

                  const Divider(height: 40),
                  _buildSectionTitle('Location'),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openMap,
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('View Destination on Map'),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
                    ),
                  ),

                  const SizedBox(height: 40),
                  _buildSectionTitle('Customer Reviews'),
                  _reviewInputSection(),
                  _reviewsList(firestoreService),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Starting From', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  Text('₹${package!.pricePerPerson.toInt()}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
                ],
              ),
            ),
            Expanded(
              child: ElevatedButton(
                onPressed: package!.availableSlots > 0 
                  ? () => Navigator.pushNamed(context, '/booking', arguments: package)
                  : null,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16), backgroundColor: Colors.blue, foregroundColor: Colors.white),
                child: Text(package!.availableSlots > 0 ? 'Book My Trip' : 'Sold Out'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blueGrey),
          const SizedBox(width: 12),
          Text('$label: ', style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _reviewInputSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: List.generate(5, (index) => IconButton(
                icon: Icon(index < _rating ? Icons.star : Icons.star_border, color: Colors.amber),
                onPressed: () => setState(() => _rating = index + 1),
              )),
            ),
            TextField(
              controller: _reviewController,
              decoration: const InputDecoration(hintText: 'Share your trip experience...', border: InputBorder.none),
              maxLines: 2,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _submitReview, child: const Text('Post Review')),
            )
          ],
        ),
      ),
    );
  }

  Future<void> _submitReview() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);
    final user = authService.currentUser;
    if (user == null) return;
    if (_reviewController.text.isEmpty) return;

    await firestoreService.addReview(package!.id, {
      'userName': user.displayName ?? user.email?.split('@')[0] ?? 'Explorer',
      'rating': _rating,
      'comment': _reviewController.text,
      'userId': user.uid,
    });
    _reviewController.clear();
    setState(() => _rating = 5);
  }

  Widget _reviewsList(FirestoreService service) {
    return StreamBuilder<QuerySnapshot>(
      stream: service.getReviews(package!.id),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final reviews = snapshot.data!.docs;
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: reviews.length,
          itemBuilder: (context, index) {
            final data = reviews[index].data() as Map<String, dynamic>;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(data['userName']),
              subtitle: Text(data['comment']),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  Text(' ${data['rating']}'),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
