import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:smart_tour_flutter/models/travel_package.dart';
import 'package:smart_tour_flutter/services/auth_service.dart';
import 'package:smart_tour_flutter/services/firestore_service.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _travelersController = TextEditingController(text: '1');

  TravelPackage? package;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  int travelers = 1;
  bool _includeInsurance = false;
  bool _isSubmitting = false;

  final double insuranceRate = 1500.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    package = ModalRoute.of(context)?.settings.arguments as TravelPackage?;
  }

  Future<void> _selectDate() async {
    if (package == null) return;

    final picked = await showDatePicker(
      context: context,
      initialDate: package!.availableStartDate,
      firstDate: package!.availableStartDate,
      lastDate: package!.availableEndDate,
      helpText: 'Select a Date within Trip Availability',
    );
    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) setState(() => selectedTime = picked);
  }

  double get subtotal => (package?.pricePerPerson ?? 0) * travelers;
  double get insuranceAmount => _includeInsurance ? (insuranceRate * travelers) : 0;
  double get tax => subtotal * 0.05; // 5% tax
  double get totalAmount => subtotal + insuranceAmount + tax;

  // New Alert Dialog for Confirmation
  void _showConfirmationDialog() {
    if (_formKey.currentState!.validate() && package != null && selectedDate != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm Booking?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Trip: ${package!.title}'),
              Text('Date: ${DateFormat('dd MMM yyyy').format(selectedDate!)}'),
              if (selectedTime != null) Text('Reminder: ${selectedTime!.format(context)}'),
              Text('Travelers: $travelers'),
              const SizedBox(height: 10),
              Text('Total Amount: ₹${totalAmount.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              const SizedBox(height: 20),
              const Text('Are you sure you want to proceed with this booking?'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Review Again'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                _executeBooking(); // Proceed with saving to database
              },
              child: const Text('Yes, Confirm'),
            ),
          ],
        ),
      );
    } else if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a travel date first!')));
    }
  }

  Future<void> _executeBooking() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);
    final user = authService.currentUser;

    if (user == null) return;

    final bookingMap = {
      'userId': user.uid,
      'tripId': package!.id,
      'tripTitle': package!.title,
      'destination': package!.destination,
      'travelerName': _nameController.text,
      'phone': _phoneController.text,
      'travelersCount': travelers,
      'selectedTripDate': selectedDate!.toIso8601String(),
      'reminderTime': selectedTime?.format(context) ?? 'No reminder',
      'hotelName': package!.hotelName,
      'transportMode': package!.transportMode,
      'pricePerPerson': package!.pricePerPerson,
      'subtotal': subtotal,
      'tax': tax,
      'insuranceAmount': insuranceAmount,
      'totalAmount': totalAmount,
      'includeInsurance': _includeInsurance,
    };

    setState(() => _isSubmitting = true);
    try {
      await firestoreService.addBooking(bookingMap);
      if (mounted) {
        Navigator.popUntil(context, ModalRoute.withName('/home'));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip Booked Successfully!')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (package == null) return const Scaffold(body: Center(child: Text('No package selected')));

    return Scaffold(
      appBar: AppBar(title: const Text('Book Your Journey')),
      body: _isSubmitting
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(package!.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    Text(package!.destination, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 24),
                    
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Traveler Name', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Contact Phone', border: OutlineInputBorder()),
                      keyboardType: TextInputType.phone,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _travelersController,
                      decoration: const InputDecoration(labelText: 'Number of Travelers', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      onChanged: (v) => setState(() => travelers = int.tryParse(v) ?? 1),
                      validator: (v) => int.tryParse(v ?? '') == null ? 'Enter valid number' : null,
                    ),
                    const SizedBox(height: 24),

                    const Text('Select Travel Date & Time', style: TextStyle(fontWeight: FontWeight.bold)),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(selectedDate == null ? 'Pick a Date' : DateFormat('dd MMMM yyyy').format(selectedDate!)),
                      subtitle: Text('Availability: ${DateFormat('dd/MM').format(package!.availableStartDate)} to ${DateFormat('dd/MM').format(package!.availableEndDate)}'),
                      trailing: const Icon(Icons.calendar_month, color: Colors.blue),
                      onTap: _selectDate,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(selectedTime == null ? 'Set Reminder Time (Optional)' : 'Reminder set for: ${selectedTime!.format(context)}'),
                      subtitle: const Text('Choose a time to get a travel reminder'),
                      trailing: const Icon(Icons.access_time, color: Colors.blue),
                      onTap: _selectTime,
                    ),
                    
                    const Divider(height: 40),
                    
                    SwitchListTile(
                      title: const Text('Include Travel Insurance'),
                      subtitle: Text('₹$insuranceRate per person'),
                      value: _includeInsurance,
                      onChanged: (val) => setState(() => _includeInsurance = val),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.blue.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
                      child: Column(
                        children: [
                          _priceRow('Package Cost (₹${package!.pricePerPerson.toInt()} x $travelers)', subtotal),
                          _priceRow('Tax (5%)', tax),
                          if (_includeInsurance) _priceRow('Travel Insurance', insuranceAmount),
                          const Divider(),
                          _priceRow('Grand Total', totalAmount, isTotal: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _showConfirmationDialog, // Shows Alert Dialog first
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                        child: const Text('Confirm & Book Now'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _priceRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, fontSize: isTotal ? 18 : 14)),
          Text('₹${amount.toInt()}', style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, fontSize: isTotal ? 18 : 14, color: isTotal ? Colors.blue : null)),
        ],
      ),
    );
  }
}
