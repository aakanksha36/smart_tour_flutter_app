import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_tour_flutter/models/travel_package.dart';
import 'package:smart_tour_flutter/services/auth_service.dart';
import 'package:smart_tour_flutter/services/firestore_service.dart';
import 'package:smart_tour_flutter/services/theme_provider.dart';
import 'package:smart_tour_flutter/widgets/package_card.dart';

class DestinationExplorerScreen extends StatefulWidget {
  const DestinationExplorerScreen({super.key});

  @override
  State<DestinationExplorerScreen> createState() => _DestinationExplorerScreenState();
}

class _DestinationExplorerScreenState extends State<DestinationExplorerScreen> {
  String selectedCategory = 'All';
  String searchQuery = '';
  String selectedTripType = 'All'; // All, Domestic, International
  double maxBudget = 100000;
  String sortBy = 'Price: Low to High';

  final List<String> categories = ['All', 'Adventure', 'Beach', 'Hill Station', 'Religious', 'Family', 'Honeymoon', 'Luxury'];
  final List<String> sortOptions = ['Price: Low to High', 'Price: High to Low', 'Rating'];

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Destinations'),
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: themeProvider.isDarkMode ? Colors.grey[900] : Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Column(
              children: [
                // Search
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by city or package...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                  onChanged: (val) => setState(() => searchQuery = val),
                ),
                const SizedBox(height: 12),
                
                // Trip Type Toggle (Domestic/International)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildToggleButton('All'),
                      _buildToggleButton('Domestic'),
                      _buildToggleButton('International'),
                      const SizedBox(width: 12),
                      // Category Dropdown
                      DropdownButton<String>(
                        value: selectedCategory,
                        underline: Container(),
                        icon: const Icon(Icons.filter_list),
                        items: categories.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) => setState(() => selectedCategory = v!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Search Results
          Expanded(
            child: StreamBuilder<List<TravelPackage>>(
              stream: firestoreService.getActiveTrips(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                var trips = snapshot.data ?? [];

                // Filter Logic
                trips = trips.where((t) {
                  final matchesSearch = t.title.toLowerCase().contains(searchQuery.toLowerCase()) || 
                                       t.destination.toLowerCase().contains(searchQuery.toLowerCase());
                  final matchesCategory = selectedCategory == 'All' || t.category == selectedCategory;
                  final matchesType = selectedTripType == 'All' || t.tripType == selectedTripType;
                  final matchesBudget = t.pricePerPerson <= maxBudget;
                  return matchesSearch && matchesCategory && matchesType && matchesBudget;
                }).toList();

                // Sort Logic
                if (sortBy == 'Price: Low to High') {
                  trips.sort((a, b) => a.pricePerPerson.compareTo(b.pricePerPerson));
                } else if (sortBy == 'Price: High to Low') {
                  trips.sort((a, b) => b.pricePerPerson.compareTo(a.pricePerPerson));
                } else if (sortBy == 'Rating') {
                  trips.sort((a, b) => b.hotelRating.compareTo(a.hotelRating));
                }

                if (trips.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        const Text('No trips match your criteria', style: TextStyle(color: Colors.grey, fontSize: 18)),
                      ],
                    ),
                  );
                }

                return StreamBuilder<List<String>>(
                  stream: user != null ? firestoreService.getFavoriteIds(user.uid) : Stream.value([]),
                  builder: (context, favSnapshot) {
                    final favoriteIds = favSnapshot.data ?? [];
                    
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: trips.length,
                      itemBuilder: (context, index) {
                        final package = trips[index];
                        final isFav = favoriteIds.contains(package.id);
                        
                        return Stack(
                          children: [
                            PackageCard(
                              package: package,
                              onTap: () => Navigator.pushNamed(context, '/details', arguments: package),
                            ),
                            if (user != null)
                              Positioned(
                                top: 10,
                                right: 10,
                                child: IconButton(
                                  icon: Icon(
                                    isFav ? Icons.favorite : Icons.favorite_border,
                                    color: isFav ? Colors.red : Colors.white,
                                    size: 30,
                                  ),
                                  onPressed: () => firestoreService.toggleFavorite(user.uid, package.id),
                                ),
                              ),
                          ],
                        );
                      },
                    );
                  }
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showSortDialog,
        label: const Text('Sort & Budget'),
        icon: const Icon(Icons.tune),
      ),
    );
  }

  Widget _buildToggleButton(String type) {
    bool isSelected = selectedTripType == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(type),
        selected: isSelected,
        onSelected: (val) {
          if (val) setState(() => selectedTripType = type);
        },
      ),
    );
  }

  void _showSortDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sort By', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8,
                children: sortOptions.map((opt) => ChoiceChip(
                  label: Text(opt),
                  selected: sortBy == opt,
                  onSelected: (val) {
                    if (val) {
                      setModalState(() => sortBy = opt);
                      setState(() => sortBy = opt);
                    }
                  },
                )).toList(),
              ),
              const SizedBox(height: 24),
              Text('Max Budget: ₹${maxBudget.toInt()}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Slider(
                value: maxBudget,
                min: 5000,
                max: 200000,
                divisions: 39,
                label: '₹${maxBudget.toInt()}',
                onChanged: (val) {
                  setModalState(() => maxBudget = val);
                  setState(() => maxBudget = val);
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
