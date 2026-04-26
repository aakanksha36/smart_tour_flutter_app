class TravelPackage {
  final String id;
  final String title;
  final String destination;
  final String category;
  final String tripType; // "Domestic" or "International"
  final String imageUrl;
  final String description;
  final String hotelName;
  final double hotelRating;
  final String transportMode;
  final int duration;
  final double pricePerPerson;
  final DateTime availableStartDate;
  final DateTime availableEndDate;
  final int availableSlots;
  final List<String> itinerary;
  final List<String> inclusions;
  final List<String> exclusions;
  final String mapQuery;
  final String status; // "Active" or "Inactive"

  TravelPackage({
    required this.id,
    required this.title,
    required this.destination,
    required this.category,
    required this.tripType,
    required this.imageUrl,
    required this.description,
    required this.hotelName,
    required this.hotelRating,
    required this.transportMode,
    required this.duration,
    required this.pricePerPerson,
    required this.availableStartDate,
    required this.availableEndDate,
    required this.availableSlots,
    required this.itinerary,
    required this.inclusions,
    required this.exclusions,
    required this.mapQuery,
    this.status = "Active",
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'destination': destination,
      'category': category,
      'tripType': tripType,
      'imageUrl': imageUrl,
      'description': description,
      'hotelName': hotelName,
      'hotelRating': hotelRating,
      'transportMode': transportMode,
      'duration': duration,
      'pricePerPerson': pricePerPerson,
      'availableStartDate': availableStartDate.toIso8601String(),
      'availableEndDate': availableEndDate.toIso8601String(),
      'availableSlots': availableSlots,
      'itinerary': itinerary,
      'inclusions': inclusions,
      'exclusions': exclusions,
      'mapQuery': mapQuery,
      'status': status,
    };
  }

  factory TravelPackage.fromMap(Map<String, dynamic> map, String id) {
    return TravelPackage(
      id: id,
      title: map['title'] ?? '',
      destination: map['destination'] ?? '',
      category: map['category'] ?? 'All',
      tripType: map['tripType'] ?? 'Domestic',
      imageUrl: map['imageUrl'] ?? '',
      description: map['description'] ?? '',
      hotelName: map['hotelName'] ?? '',
      hotelRating: (map['hotelRating'] ?? 0.0).toDouble(),
      transportMode: map['transportMode'] ?? '',
      duration: map['duration'] ?? 0,
      pricePerPerson: (map['pricePerPerson'] ?? 0.0).toDouble(),
      availableStartDate: DateTime.parse(map['availableStartDate']),
      availableEndDate: DateTime.parse(map['availableEndDate']),
      availableSlots: map['availableSlots'] ?? 0,
      itinerary: List<String>.from(map['itinerary'] ?? []),
      inclusions: List<String>.from(map['inclusions'] ?? []),
      exclusions: List<String>.from(map['exclusions'] ?? []),
      mapQuery: map['mapQuery'] ?? '',
      status: map['status'] ?? 'Active',
    );
  }
}
