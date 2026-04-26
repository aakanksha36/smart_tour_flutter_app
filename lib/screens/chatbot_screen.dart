import 'package:flutter/material.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      'sender': 'bot',
      'text': 'Hello! I\'m your Travel Assistant. Ask me about destinations, packages, or travel tips!'
    },
  ];

  final Map<String, List<String>> _responses = {
    'budget': [
      'For budget trips, consider Goa or Shimla. Packages start from ₹5,000.',
      'Budget-friendly destinations include Kerala backwaters and Rajasthan tours.',
    ],
    'adventure': [
      'Adventure packages: Manali trekking, Andaman snorkeling, Rishikesh rafting.',
      'Try our adventure packages in the Himalayas or coastal areas.',
    ],
    'family': [
      'Family-friendly: Kerala houseboat, Kashmir valley, Goa beaches.',
      'Safe and fun family destinations with kid-friendly activities.',
    ],
    'honeymoon': [
      'Romantic getaways: Udaipur palaces, Maldives, Paris.',
      'Luxury honeymoon packages with special arrangements.',
    ],
    'religious': [
      'Religious sites: Golden Temple, Tirupati, Varanasi, Kedarnath.',
      'Spiritual journeys to sacred places across India.',
    ],
    'hill station': [
      'Hill stations: Shimla, Manali, Ooty, Darjeeling, Nainital.',
      'Cool climates and scenic beauty in mountain destinations.',
    ],
    'beach': [
      'Beach destinations: Goa, Kerala, Andaman, Maldives.',
      'Sun, sand, and sea with water sports and relaxation.',
    ],
    'luxury': [
      'Luxury packages: Dubai, Maldives, Switzerland, Paris.',
      '5-star hotels, private tours, and premium experiences.',
    ],
    'best time': [
      'Best time depends on destination. Summer for hills, winter for beaches.',
      'Check weather and festivals for the best travel experience.',
    ],
    'hotel': [
      'Hotels range from budget to 5-star. All include breakfast and basic amenities.',
      'Rated hotels with good reviews and convenient locations.',
    ],
    'itinerary': [
      'Itineraries include sightseeing, meals, and local transport.',
      'Customizable itineraries based on your preferences.',
    ],
    'booking': [
      'Book directly through the app. Fill details and confirm.',
      'Secure booking with instant confirmation and payment options.',
    ],
    'goa': ['Goa offers beaches, nightlife, and Portuguese architecture.'],
    'manali': ['Manali has mountains, adventure sports, and scenic valleys.'],
    'kerala': ['Kerala features backwaters, spices, and cultural heritage.'],
    'shimla': ['Shimla is a colonial hill station with beautiful views.'],
    'amritsar': ['Golden Temple and Wagah border are main attractions.'],
    'udaipur': ['City of Lakes with palaces and romantic ambiance.'],
    'andaman': ['Island paradise with beaches and marine life.'],
    'kashmir': ['Heaven on earth with valleys, lakes, and mountains.'],
  };

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    final userMessage = _controller.text.trim().toLowerCase();
    setState(() {
      _messages.add({'sender': 'user', 'text': _controller.text.trim()});
    });

    _controller.clear();

    // Find response
    String botResponse = _getBotResponse(userMessage);

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _messages.add({'sender': 'bot', 'text': botResponse});
        });
      }
    });
  }

  String _getBotResponse(String userMessage) {
    for (final key in _responses.keys) {
      if (userMessage.contains(key)) {
        final responses = _responses[key]!;
        return responses[DateTime.now().millisecondsSinceEpoch % responses.length];
      }
    }

    // Default responses
    final defaults = [
      'I can help with travel information. Try asking about destinations or packages.',
      'Ask me about budget trips, adventure packages, or best times to visit.',
      'I know about various destinations. What interests you?',
    ];

    return defaults[DateTime.now().millisecondsSinceEpoch % defaults.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Assistant'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isUser = message['sender'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      message['text']!,
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Ask about travel...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  mini: true,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}