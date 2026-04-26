import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_tour_flutter/models/travel_package.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Collection References
  CollectionReference get _bookingsRef => _db.collection('bookings');
  CollectionReference get _usersRef => _db.collection('users');
  CollectionReference get _favoritesRef => _db.collection('favorites');
  CollectionReference get _tripsRef => _db.collection('trips');

  // --- User Profile & Roles ---
  Future<void> saveUserData(String uid, Map<String, dynamic> data) async {
    await _usersRef.doc(uid).set(data, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot> getUserData(String uid) {
    return _usersRef.doc(uid).snapshots();
  }

  Future<String> getUserRole(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (doc.exists) {
      return (doc.data() as Map<String, dynamic>)['role'] ?? 'user';
    }
    return 'user';
  }

  // --- Trips (Admin CRUD) ---
  Future<void> addTrip(TravelPackage trip) async {
    await _tripsRef.add(trip.toMap());
  }

  Future<void> updateTrip(TravelPackage trip) async {
    await _tripsRef.doc(trip.id).update(trip.toMap());
  }

  Future<void> deleteTrip(String tripId) async {
    await _tripsRef.doc(tripId).delete();
  }

  Stream<List<TravelPackage>> getAllTrips() {
    return _tripsRef.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => TravelPackage.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Stream<List<TravelPackage>> getActiveTrips() {
    return _tripsRef
        .where('status', isEqualTo: 'Active')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TravelPackage.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // --- Bookings ---
  Future<void> addBooking(Map<String, dynamic> bookingData) async {
    return _db.runTransaction((transaction) async {
      final tripRef = _tripsRef.doc(bookingData['tripId']);
      final tripSnapshot = await transaction.get(tripRef);
      
      if (!tripSnapshot.exists) throw Exception("Trip does not exist!");
      
      int currentSlots = tripSnapshot.get('availableSlots');
      int requestedSlots = bookingData['travelersCount'];
      
      if (currentSlots < requestedSlots) throw Exception("Not enough slots available!");
      
      transaction.update(tripRef, {'availableSlots': currentSlots - requestedSlots});
      transaction.set(_bookingsRef.doc(), {
        ...bookingData,
        'createdAt': FieldValue.serverTimestamp(),
        'bookingStatus': 'confirmed',
      });
    });
  }

  Stream<List<Map<String, dynamic>>> getMyBookings(String uid) {
    return _bookingsRef
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {...doc.data() as Map<String, dynamic>, 'id': doc.id})
            .toList());
  }

  Stream<List<Map<String, dynamic>>> getAllBookings() {
    return _bookingsRef.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => {...doc.data() as Map<String, dynamic>, 'id': doc.id})
        .toList());
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _bookingsRef.doc(bookingId).update({'bookingStatus': status});
  }

  // --- Favorites ---
  Future<void> toggleFavorite(String uid, String tripId) async {
    final docRef = _favoritesRef.doc('${uid}_$tripId');
    final doc = await docRef.get();
    if (doc.exists) {
      await docRef.delete();
    } else {
      await docRef.set({
        'userId': uid,
        'tripId': tripId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Stream<List<String>> getFavoriteIds(String uid) {
    return _favoritesRef
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => (doc.data() as Map)['tripId'] as String).toList());
  }

  // --- Reviews ---
  Future<void> addReview(String tripId, Map<String, dynamic> reviewData) async {
    await _db.collection('trips').doc(tripId).collection('reviews').add({
      ...reviewData,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getReviews(String tripId) {
    return _db.collection('trips').doc(tripId).collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // --- INITIAL DATA INJECTION ---
  Future<void> seedInitialTrips() async {
    final existingTrips = await _tripsRef.get();
    for (var doc in existingTrips.docs) {
      await doc.reference.delete();
    }

    final List<TravelPackage> initialTrips = [
      TravelPackage(
        id: '',
        title: 'Goa Beach Paradise',
        destination: 'Goa',
        category: 'Beach',
        tripType: 'Domestic',
        imageUrl: 'https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?w=800',
        description: 'Enjoy the sun, sand, and sea in India\'s favorite beach destination.',
        hotelName: 'Taj Holiday Village',
        hotelRating: 4.8,
        transportMode: 'Flight',
        duration: 5,
        pricePerPerson: 25000,
        availableStartDate: DateTime.now().add(const Duration(days: 7)),
        availableEndDate: DateTime.now().add(const Duration(days: 60)),
        availableSlots: 20,
        itinerary: ['Day 1: Arrival & Beachside', 'Day 2: Water Sports', 'Day 3: North Goa Tour', 'Day 4: South Goa Heritage', 'Day 5: Departure'],
        inclusions: ['Breakfast', 'Transfers', 'Guide'],
        exclusions: ['Lunch', 'Personal Expenses'],
        mapQuery: 'Goa Beaches',
      ),
      TravelPackage(
        id: '',
        title: 'Manali Snow Adventure',
        destination: 'Manali',
        category: 'Hill Station',
        tripType: 'Domestic',
        imageUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
        description: 'Breathtaking mountains and thrilling snow activities await you.',
        hotelName: 'Snow Valley Resorts',
        hotelRating: 4.2,
        transportMode: 'Bus',
        duration: 4,
        pricePerPerson: 18000,
        availableStartDate: DateTime.now().add(const Duration(days: 10)),
        availableEndDate: DateTime.now().add(const Duration(days: 45)),
        availableSlots: 15,
        itinerary: ['Day 1: Arrival', 'Day 2: Solang Valley', 'Day 3: Rohtang Pass', 'Day 4: Local Market & Departure'],
        inclusions: ['Dinner', 'Activity Gear'],
        exclusions: ['Rohtang Permit'],
        mapQuery: 'Manali Mall Road',
      ),
      TravelPackage(
        id: '',
        title: 'Kerala Backwaters Stay',
        destination: 'Alleppey',
        category: 'Family',
        tripType: 'Domestic',
        imageUrl: 'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=800',
        description: 'Relax in a luxury houseboat moving slowly through the palm-fringed backwaters.',
        hotelName: 'Lake Palace Resort',
        hotelRating: 4.5,
        transportMode: 'Train',
        duration: 6,
        pricePerPerson: 22000,
        availableStartDate: DateTime.now().add(const Duration(days: 5)),
        availableEndDate: DateTime.now().add(const Duration(days: 90)),
        availableSlots: 10,
        itinerary: ['Day 1: Kochi Arrival', 'Day 2: Houseboat Check-in', 'Day 3: Backwater Cruise', 'Day 4: Village Walk', 'Day 5: Spa Day', 'Day 6: Departure'],
        inclusions: ['All Meals', 'Houseboat Stay'],
        exclusions: ['Laundry'],
        mapQuery: 'Alleppey Backwaters',
      ),
      TravelPackage(
        id: '',
        title: 'Dubai Luxury Escape',
        destination: 'Dubai',
        category: 'Luxury',
        tripType: 'International',
        imageUrl: 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800',
        description: 'Experience the glitz and glamour of Dubai, including Burj Khalifa and Desert Safari.',
        hotelName: 'Burj Al Arab',
        hotelRating: 5.0,
        transportMode: 'Flight',
        duration: 5,
        pricePerPerson: 85000,
        availableStartDate: DateTime.now().add(const Duration(days: 30)),
        availableEndDate: DateTime.now().add(const Duration(days: 120)),
        availableSlots: 8,
        itinerary: ['Day 1: City Tour', 'Day 2: Burj Khalifa', 'Day 3: Desert Safari', 'Day 4: Yacht Party', 'Day 5: Departure'],
        inclusions: ['Visa', 'Breakfast', 'Luxury Car'],
        exclusions: ['Flights'],
        mapQuery: 'Downtown Dubai',
      ),
      TravelPackage(
        id: '',
        title: 'Amritsar Golden Spiritual',
        destination: 'Amritsar',
        category: 'Religious',
        tripType: 'Domestic',
        imageUrl: 'https://images.unsplash.com/photo-1587135941948-670b381f08ce?w=800',
        description: 'A divine journey to the Golden Temple and Wagah Border.',
        hotelName: 'Ramada by Wyndham',
        hotelRating: 4.1,
        transportMode: 'Train',
        duration: 3,
        pricePerPerson: 12000,
        availableStartDate: DateTime.now().add(const Duration(days: 3)),
        availableEndDate: DateTime.now().add(const Duration(days: 180)),
        availableSlots: 25,
        itinerary: ['Day 1: Temple Visit', 'Day 2: Wagah Border', 'Day 3: Local Food & Departure'],
        inclusions: ['Hotel', 'Langar Experience'],
        exclusions: ['Shopping'],
        mapQuery: 'Golden Temple',
      ),
      TravelPackage(
        id: '',
        title: 'Udaipur Romantic Getaway',
        destination: 'Udaipur',
        category: 'Honeymoon',
        tripType: 'Domestic',
        imageUrl: 'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=800',
        description: 'The City of Lakes offers a majestic romantic experience for couples.',
        hotelName: 'Taj Lake Palace',
        hotelRating: 4.9,
        transportMode: 'Flight',
        duration: 4,
        pricePerPerson: 35000,
        availableStartDate: DateTime.now().add(const Duration(days: 15)),
        availableEndDate: DateTime.now().add(const Duration(days: 60)),
        availableSlots: 5,
        itinerary: ['Day 1: Lake Pichola', 'Day 2: Palace Visit', 'Day 3: Romantic Dinner', 'Day 4: Departure'],
        inclusions: ['Candlelight Dinner', 'Flower Decor'],
        exclusions: ['Photoshoot Cost'],
        mapQuery: 'Lake Pichola Udaipur',
      ),
      TravelPackage(
        id: '',
        title: 'Andaman Island Hopping',
        destination: 'Port Blair',
        category: 'Adventure',
        tripType: 'Domestic',
        imageUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
        description: 'Snorkeling, scuba diving and pristine beaches in the heart of the ocean.',
        hotelName: 'SeaShell Harbour',
        hotelRating: 4.4,
        transportMode: 'Flight',
        duration: 7,
        pricePerPerson: 42000,
        availableStartDate: DateTime.now().add(const Duration(days: 20)),
        availableEndDate: DateTime.now().add(const Duration(days: 75)),
        availableSlots: 12,
        itinerary: ['Day 1: Arrival', 'Day 2: Havelock Island', 'Day 3: Scuba Diving', 'Day 4: Radhanagar Beach', 'Day 5: Neil Island', 'Day 6: Coral Reef', 'Day 7: Departure'],
        inclusions: ['Ferry Tickets', 'Scuba Kit'],
        exclusions: ['Underwater Photos'],
        mapQuery: 'Havelock Island',
      ),
      TravelPackage(
        id: '',
        title: 'Jaipur Heritage Walk',
        destination: 'Jaipur',
        category: 'Family',
        tripType: 'Domestic',
        imageUrl: 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=800',
        description: 'Explore the Pink City\'s forts, palaces and vibrant bazaars.',
        hotelName: 'Fairmont Jaipur',
        hotelRating: 4.7,
        transportMode: 'Bus',
        duration: 3,
        pricePerPerson: 16000,
        availableStartDate: DateTime.now().add(const Duration(days: 2)),
        availableEndDate: DateTime.now().add(const Duration(days: 120)),
        availableSlots: 30,
        itinerary: ['Day 1: Amer Fort', 'Day 2: City Palace', 'Day 3: Hawa Mahal & Departure'],
        inclusions: ['Camel Ride', 'Monument Fees'],
        exclusions: ['Shopping'],
        mapQuery: 'Jaipur Hawa Mahal',
      ),
      TravelPackage(
        id: '',
        title: 'Leh Ladakh Expedition',
        destination: 'Ladakh',
        category: 'Adventure',
        tripType: 'Domestic',
        imageUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
        description: 'A once-in-a-lifetime bike trip through the highest motorable roads.',
        hotelName: 'The Grand Dragon',
        hotelRating: 4.6,
        transportMode: 'Flight',
        duration: 9,
        pricePerPerson: 55000,
        availableStartDate: DateTime.now().add(const Duration(days: 40)),
        availableEndDate: DateTime.now().add(const Duration(days: 90)),
        availableSlots: 10,
        itinerary: ['Day 1: Acclimatization', 'Day 2: Leh Sightseeing', 'Day 3: Nubra Valley', 'Day 4: Pangong Lake', 'Day 5: Khardung La', 'Day 6: Monasteries', 'Day 7: Local Culture', 'Day 8: Leisure', 'Day 9: Departure'],
        inclusions: ['Bike Rental', 'Oxygen Support'],
        exclusions: ['Fuel'],
        mapQuery: 'Pangong Lake',
      ),
      TravelPackage(
        id: '',
        title: 'Shimla Summer Holiday',
        destination: 'Shimla',
        category: 'Hill Station',
        tripType: 'Domestic',
        imageUrl: 'https://images.unsplash.com/photo-1626621341517-bbf3d9990a23?w=800',
        description: 'Escape the heat with colonial charm and cool mountain breezes.',
        hotelName: 'The Oberoi Cecil',
        hotelRating: 4.8,
        transportMode: 'Bus',
        duration: 3,
        pricePerPerson: 14000,
        availableStartDate: DateTime.now().add(const Duration(days: 4)),
        availableEndDate: DateTime.now().add(const Duration(days: 150)),
        availableSlots: 22,
        itinerary: ['Day 1: Mall Road', 'Day 2: Kufri', 'Day 3: Ridge & Departure'],
        inclusions: ['Breakfast', 'Toy Train Ride'],
        exclusions: ['Lunch'],
        mapQuery: 'Shimla Mall Road',
      ),
      TravelPackage(
        id: '',
        title: 'Munnar Tea Gardens',
        destination: 'Munnar',
        category: 'Family',
        tripType: 'Domestic',
        imageUrl: 'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=800',
        description: 'Rolling hills covered in lush tea plantations as far as the eye can see.',
        hotelName: 'Fragrant Nature',
        hotelRating: 4.3,
        transportMode: 'Bus',
        duration: 4,
        pricePerPerson: 19000,
        availableStartDate: DateTime.now().add(const Duration(days: 8)),
        availableEndDate: DateTime.now().add(const Duration(days: 80)),
        availableSlots: 18,
        itinerary: ['Day 1: Arrival', 'Day 2: Tea Museum', 'Day 3: Eravikulam Park', 'Day 4: Departure'],
        inclusions: ['Tea Tasting', 'Stay'],
        exclusions: ['Personal Jeep Hire'],
        mapQuery: 'Munnar Tea Museum',
      ),
      TravelPackage(
        id: '',
        title: 'Paris Art & Culture',
        destination: 'Paris',
        category: 'Luxury',
        tripType: 'International',
        imageUrl: 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800',
        description: 'Explore the Louvre, Eiffel Tower and the romantic streets of Paris.',
        hotelName: 'The Ritz Paris',
        hotelRating: 5.0,
        transportMode: 'Flight',
        duration: 6,
        pricePerPerson: 150000,
        availableStartDate: DateTime.now().add(const Duration(days: 50)),
        availableEndDate: DateTime.now().add(const Duration(days: 100)),
        availableSlots: 6,
        itinerary: ['Day 1: Arrival', 'Day 2: Eiffel Tower', 'Day 3: Louvre Museum', 'Day 4: Seine Cruise', 'Day 5: Disney World', 'Day 6: Departure'],
        inclusions: ['Euro Tunnel', 'Breakfast'],
        exclusions: ['Visa'],
        mapQuery: 'Eiffel Tower',
      ),
    ];

    for (var trip in initialTrips) {
      await addTrip(trip);
    }
  }
}
