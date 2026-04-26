import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Smart Tour'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Company Banner
            Container(
              height: 200,
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage('https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=800'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                ),
                child: const Center(
                  child: Text(
                    'Smart Tour Pvt. Ltd.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Our Mission',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'To provide seamless, unforgettable travel experiences through innovative technology and personalized service. We aim to make world-class tourism accessible to everyone.',
                    style: TextStyle(fontSize: 16, height: 1.5, color: Colors.blueGrey),
                  ),
                  
                  const SizedBox(height: 30),
                  const Text(
                    'What We Offer',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  _buildServiceItem(Icons.verified_user, 'Verified Packages', 'Hand-picked destinations and hotels.'),
                  _buildServiceItem(Icons.support_agent, '24/7 Support', 'Dedicated travel assistants for your trip.'),
                  _buildServiceItem(Icons.payments, 'Best Prices', 'Competitive pricing with no hidden charges.'),
                  _buildServiceItem(Icons.security, 'Travel Insurance', 'Ensuring your safety throughout the journey.'),

                  const SizedBox(height: 30),
                  const Text(
                    'Why Choose Us?',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Smart Tour is not just a booking app; it is your personal travel companion. We utilize AI to recommend the best spots and offer real-time booking management to keep your vacations stress-free.',
                    style: TextStyle(fontSize: 16, height: 1.5),
                  ),

                  const Divider(height: 60),
                  const Text(
                    'Contact Information',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  _buildContactTile(Icons.email, 'Support Email', 'support@smarttour.com'),
                  _buildContactTile(Icons.phone, 'Customer Care', '+91 98765 43210'),
                  _buildContactTile(Icons.location_on, 'Head Office', '123 Travel Lane, Mumbai, MH, India'),

                  const SizedBox(height: 40),
                  Center(
                    child: Text(
                      'v1.2.0 - Built for Travelers',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceItem(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue.withOpacity(0.1),
            child: Icon(icon, color: Colors.blue),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(desc, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueGrey, size: 20),
          const SizedBox(width: 12),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}
