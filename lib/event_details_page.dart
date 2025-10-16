import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'home_page.dart'; // Import to get the Event class
import 'booking_page.dart';

class EventDetailsPage extends StatelessWidget {
  final Event event;

  const EventDetailsPage({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      // NEW: A FloatingActionButton is better for a primary action
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookingPage())),
        label: const Text("Book Tickets"),
        icon: const Icon(Icons.confirmation_number_outlined),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(event.title, style: const TextStyle(shadows: [Shadow(blurRadius: 10, color: Colors.black)])),
              background: Hero(
                tag: 'event_image_${event.id}',
                child: Image.network(event.imageUrl, fit: BoxFit.cover),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              // NEW: Subtle background color for the content area
              color: Colors.grey.withOpacity(0.05),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- NEW: A more visually appealing info section ---
                    Row(
                      children: [
                        _buildInfoTile(
                          icon: Icons.calendar_today_outlined,
                          label: "Date",
                          value: DateFormat('MMM d, yyyy').format(event.date),
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 16),
                        _buildInfoTile(
                          icon: Icons.location_on_outlined,
                          label: "Location",
                          value: event.location,
                          color: Colors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // --- NEW: Better structured content ---
                    Text(
                      event.title,
                      style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    _buildOrganizerInfo(textTheme),
                    const Divider(height: 32, thickness: 1),
                    Text(
                      "About this Event",
                      style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      event.description,
                      style: textTheme.bodyLarge?.copyWith(height: 1.6, color: Colors.black87),
                    ),
                    // Leave space for the floating action button at the bottom
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  // --- NEW: Helper widget for the styled info tiles (Date/Location) ---
  Widget _buildInfoTile({required IconData icon, required String label, required String value, required Color color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  // --- NEW: Helper widget for the organizer info ---
  Widget _buildOrganizerInfo(TextTheme textTheme) {
    return Card(
      elevation: 0,
      color: Colors.blueGrey.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: const ListTile(
        leading: CircleAvatar(
          // In a real app, this would be the organizer's profile picture
          child: Icon(Icons.person),
        ),
        title: Text("Event Organizers Inc."),
        subtitle: Text("Official Organizer"),
      ),
    );
  }
}