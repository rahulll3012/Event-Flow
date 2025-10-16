import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:intl/intl.dart';

import 'booking_page.dart';
import 'event_details_page.dart';
import 'my_bookings_page.dart';

// --- UPDATED: Added a 'description' field ---
class Event {
  final String id;
  final String title;
  final String imageUrl;
  final String location;
  final DateTime date;
  final String category;
  final String description; // <-- ADDED THIS

  Event({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.location,
    required this.date,
    required this.category,
    required this.description, // <-- AND THIS
  });
}

// --- UPDATED: Added descriptions to the event data ---
final List<Event> allEvents = [
  Event(id: '1', title: 'Indie Music Fest', imageUrl: 'https://images.unsplash.com/photo-1524368535928-5b5e00ddc76b?auto=format&fit=crop&w=1350&q=80', location: 'Mumbai, MH', date: DateTime(2025, 9, 10), category: 'Music', description: 'A spectacular celebration of independent music artists from across the country. Join us for a weekend of unforgettable performances.'),
  Event(id: '2', title: 'Rock Revival', imageUrl: 'https://images.unsplash.com/photo-1575459345227-90976105d1a6?auto=format&fit=crop&w=1350&q=80', location: 'Bengaluru, KA', date: DateTime(2025, 10, 5), category: 'Music', description: 'Experience the raw energy of rock music with legendary bands and emerging talents lighting up the stage.'),
  Event(id: '3', title: 'Flutter DevCon India', imageUrl: 'https://images.unsplash.com/photo-1515879218367-8466d910aaa4?auto=format&fit=crop&w=1350&q=80', location: 'Bhadsali, HP', date: DateTime(2025, 11, 20), category: 'Tech', description: 'The largest gathering of Flutter developers in India. Explore the latest trends, network with experts, and enhance your skills.'),
  Event(id: '4', title: 'AI & The Future', imageUrl: 'https://images.unsplash.com/photo-1535223289827-42f1e9919769?auto=format&fit=crop&w=1350&q=80', location: 'Pune, MH', date: DateTime(2025, 12, 1), category: 'Tech', description: 'A deep dive into the world of Artificial Intelligence and its impact on our future. Featuring keynote speakers from leading tech companies.'),
  Event(id: '5', title: 'Indian Football League', imageUrl: 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?auto=format&fit=crop&w=1350&q=80', location: 'Kolkata, WB', date: DateTime(2025, 9, 15), category: 'Sports', description: 'Witness the thrill of the final match of the Indian Football League. An electrifying atmosphere and top-tier football action await.'),
  Event(id: '6', title: 'Pro Kabaddi League', imageUrl: 'https://images.unsplash.com/photo-1552667466-07770ae110d0?auto=format&fit=crop&w=1350&q=80', location: 'Delhi, DL', date: DateTime(2025, 10, 25), category: 'Sports', description: 'Cheer for your favorite teams as they battle it out on the mat in the action-packed Pro Kabaddi League finals.'),
];


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final List<Event> musicEvents = allEvents.where((e) => e.category == 'Music').toList();
  final List<Event> techEvents = allEvents.where((e) => e.category == 'Tech').toList();
  final List<Event> sportsEvents = allEvents.where((e) => e.category == 'Sports').toList();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Events"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            // --- ACTIVATED: Navigates to MyBookingsPage ---
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyBookingsPage())),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.music_note), text: "Music"),
            Tab(icon: Icon(Icons.computer), text: "Tech"),
            Tab(icon: Icon(Icons.sports_soccer), text: "Sports"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          EventListTab(events: musicEvents),
          EventListTab(events: techEvents),
          EventListTab(events: sportsEvents),
        ],
      ),
    );
  }
}

class EventListTab extends StatelessWidget {
  final List<Event> events;
  const EventListTab({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final carouselImages = events.take(3).map((e) => e.imageUrl).toList();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const TextField(
              decoration: InputDecoration(
                hintText: "Search events...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(25.0))),
              ),
            ),
            const SizedBox(height: 20),
            if (carouselImages.isNotEmpty)
              CarouselSlider.builder(
                itemCount: carouselImages.length,
                itemBuilder: (context, index, realIndex) {
                  return Container(
                    width: MediaQuery.of(context).size.width,
                    margin: const EdgeInsets.symmetric(horizontal: 5.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(image: NetworkImage(carouselImages[index]), fit: BoxFit.cover),
                    ),
                  );
                },
                options: CarouselOptions(height: 200.0, autoPlay: true, enlargeCenterPage: true),
              ),
            const SizedBox(height: 20),
            ListView.builder(
              itemCount: events.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) => EventCard(event: events[index]),
            ),
          ],
        ),
      ),
    );
  }
}

class EventCard extends StatelessWidget {
  final Event event;
  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // --- ACTIVATED: Tapping the card navigates to the details page ---
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventDetailsPage(event: event)),
        );
      },
      child: Card(
        elevation: 5,
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'event_image_${event.id}',
              child: Image.network(event.imageUrl, height: 150, width: double.infinity, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(DateFormat.yMMMd().format(event.date)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(event.location),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      // --- ACTIVATED: This button now navigates to the booking page ---
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const BookingPage()));
                      },
                      child: const Text("Book Now"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}