import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Add intl package to your pubspec.yaml for date formatting

// A model to represent a single booking
class Booking {
  final String id;
  final String eventName;
  final String location;
  final DateTime date;
  BookingStatus status;

  Booking({
    required this.id,
    required this.eventName,
    required this.location,
    required this.date,
    this.status = BookingStatus.upcoming,
  });
}

// Enum to represent the status of a booking
enum BookingStatus { upcoming, completed, cancelled }

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  // A list to hold all bookings. In a real app, this would come from an API.
  late List<Booking> _allBookings;

  @override
  void initState() {
    super.initState();
    // Initialize with dummy data
    _allBookings = [
      Booking(id: '1', eventName: 'Flutter Forward', location: 'Nairobi, Kenya', date: DateTime(2025, 9, 20)),
      Booking(id: '2', eventName: 'Google I/O', location: 'Mountain View, CA', date: DateTime(2026, 5, 15)),
      Booking(id: '3', eventName: 'Tech Conference 2024', location: 'Bengaluru, India', date: DateTime(2024, 11, 5), status: BookingStatus.completed),
      Booking(id: '4', eventName: 'Design Workshop', location: 'Online', date: DateTime(2024, 7, 10), status: BookingStatus.completed),
      Booking(id: '5', eventName: 'Startup Pitch Night', location: 'San Francisco, CA', date: DateTime(2025, 10, 1), status: BookingStatus.cancelled),
      Booking(id: '6', eventName: 'Mobile Dev Summit', location: 'London, UK', date: DateTime(2025, 11, 22)),
    ];
    // This will check for and update completed bookings based on the current date
    _updateBookingStatus();
  }

  // Checks dates to automatically move bookings to "Completed"
  void _updateBookingStatus() {
    final now = DateTime.now();
    for (var booking in _allBookings) {
      if (booking.status == BookingStatus.upcoming && booking.date.isBefore(now)) {
        booking.status = BookingStatus.completed;
      }
    }
  }


  // Method to handle booking cancellation
  void _cancelBooking(String bookingId) {
    setState(() {
      final booking = _allBookings.firstWhere((b) => b.id == bookingId);
      booking.status = BookingStatus.cancelled;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Booking has been cancelled."),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  // Helper to filter bookings based on status
  List<Booking> get _upcomingBookings => _allBookings.where((b) => b.status == BookingStatus.upcoming).toList();
  List<Booking> get _completedBookings => _allBookings.where((b) => b.status == BookingStatus.completed).toList();
  List<Booking> get _cancelledBookings => _allBookings.where((b) => b.status == BookingStatus.cancelled).toList();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // The number of tabs
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 220.0,
              floating: false,
              pinned: true,
              snap: false,
              elevation: 4,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text("My Bookings"),
                background: Image.network(
                  'https://images.unsplash.com/photo-1501281668745-f7f57925c3b4?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1470&q=80',
                  fit: BoxFit.cover,
                  color: Colors.black.withOpacity(0.4),
                  colorBlendMode: BlendMode.darken,
                ),
              ),
              bottom: const TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.event_available), text: "Upcoming"),
                  Tab(icon: Icon(Icons.event_busy), text: "Cancelled"),
                  Tab(icon: Icon(Icons.event_note), text: "Completed"),
                ],
              ),
            ),
            SliverFillRemaining(
              child: TabBarView(
                children: [
                  _buildBookingList(_upcomingBookings),
                  _buildBookingList(_cancelledBookings),
                  _buildBookingList(_completedBookings),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget to build the list of bookings for each tab
  Widget _buildBookingList(List<Booking> bookings) {
    if (bookings.isEmpty) {
      return const Center(
        child: Text(
          "No bookings found.",
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8.0),
      itemCount: bookings.length,
      itemBuilder: (BuildContext context, int index) {
        final booking = bookings[index];
        final isInactive = booking.status == BookingStatus.completed || booking.status == BookingStatus.cancelled;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            leading: Icon(
              Icons.event_seat,
              color: isInactive ? Colors.grey : Theme.of(context).primaryColor,
            ),
            title: Text(
              booking.eventName,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isInactive ? Colors.grey.shade600 : Colors.black,
              ),
            ),
            subtitle: Text(
              "${booking.location}\n${DateFormat.yMMMd().format(booking.date)}",
              style: TextStyle(color: isInactive ? Colors.grey : Colors.black54),
            ),
            trailing: _buildTrailingWidget(booking),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  // Helper to build the trailing widget based on booking status
  Widget? _buildTrailingWidget(Booking booking) {
    switch (booking.status) {
      case BookingStatus.upcoming:
        return TextButton(
          onPressed: () => _cancelBooking(booking.id),
          child: const Text("Cancel", style: TextStyle(color: Colors.red)),
        );
      case BookingStatus.cancelled:
        return const Text("Cancelled", style: TextStyle(color: Colors.grey));
      case BookingStatus.completed:
        return const Icon(Icons.check_circle, color: Colors.green);
      default:
        return null;
    }
  }
}