// ignore_for_file: avoid_print, unused_import

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/event_card.dart';
import 'profile_screen.dart';
import 'notification_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = "All";
  String searchQuery = "";
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _chipsKey = GlobalKey();
  final GlobalKey _eventsKey = GlobalKey();

  void scrollToChips() {
    final context = _chipsKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
      );
    }
  }

  void scrollToEvents() {
    final context = _eventsKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  Widget buildCategoryChip(String category) {
    final bool isSelected = selectedCategory == category;

    return ChoiceChip(
      label: Text(category),
      selected: isSelected,
      selectedColor: const Color.fromARGB(255, 72, 107, 112),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) {
        setState(() {
          selectedCategory = category;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),

      body: SingleChildScrollView(
        controller: _scrollController, // ✅ ONLY ADDITION
        child: Column(
          children: [
            // ================= HEADER =================
            Container(
              padding: const EdgeInsets.fromLTRB(16, 35, 16, 15),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Campus Events Hub",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  TextButton(
                    onPressed: scrollToEvents,
                    child: const Text("Events"),
                  ),

                  TextButton(
                    onPressed: scrollToChips,
                    child: const Text("Categories"),
                  ),

                  const SizedBox(width: 6),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    },
                    child: const CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(0xFFE8F5E9),
                      child: Icon(
                        Icons.person,
                        size: 18,
                        color: Color.fromARGB(255, 107, 175, 227),
                      ),
                    ),
                  ),

                  IconButton(
                    icon: const Icon(Icons.notifications_none, size: 22),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ================= HERO SECTION (UNCHANGED) =================
            Stack(
              children: [
                Image.asset(
                  'assets/images/PSCMR.jpg',
                  height: 280,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Container(
                  height: 280,
                  color: Colors.black.withValues(alpha: 0.45),
                ),
                Positioned(
                  left: 20,
                  top: 60,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            66,
                            101,
                            121,
                          ),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: scrollToEvents, // optional improvement
                        child: const Text("Discover What's Happening"),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        "Campus Events",
                        style: TextStyle(
                          fontSize: 26,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Text(
                        "Hub",
                        style: TextStyle(
                          fontSize: 26,
                          color: Color.fromARGB(255, 81, 166, 188),
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        "Your one-stop destination for all academic and non-academic events.",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ================= SEARCH =================
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
              child: Material(
                elevation: 3,
                borderRadius: BorderRadius.circular(18),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Search events, venues...",
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color.fromARGB(255, 78, 194, 203),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),

            // ================= CHIPS (UNCHANGED UI + KEY ADDED) =================
            Padding(
              key: _chipsKey,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildCategoryChip("All"),
                  buildCategoryChip("Academic"),
                  buildCategoryChip("Cultural"),
                  buildCategoryChip("Sports"),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  buildCategoryChip("Technical"),
                  const SizedBox(width: 15),
                  buildCategoryChip("Workshop"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ================= EVENTS TITLE + LIST  =================
            Container(
              key: _eventsKey,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Upcoming Events",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ================= EVENTS LIST =================
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('events')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text("No events available"),
                          ),
                        );
                      }

                      final events = snapshot.data!.docs;

                      final filteredEvents = events.where((event) {
                        final data = event.data() as Map<String, dynamic>;

                        final matchesCategory =
                            selectedCategory == "All" ||
                            data['category'] == selectedCategory;

                        final matchesSearch =
                            (data['title'] ?? '')
                                .toString()
                                .toLowerCase()
                                .contains(searchQuery) ||
                            (data['location'] ?? '')
                                .toString()
                                .toLowerCase()
                                .contains(searchQuery);

                        return matchesCategory && matchesSearch;
                      }).toList();
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredEvents.length,
                          itemBuilder: (context, index) {
                            final data =
                                filteredEvents[index].data()
                                    as Map<String, dynamic>;

                            return EventCard(
                              image: data['image'] ?? '',
                              title: data['title'] ?? '',
                              category: data['category'] ?? '',
                              date: data['date'] ?? '',
                              time: data['time'] ?? '',
                              location: data['location'] ?? '',
                              description: data['description'] ?? '',
                            );
                          },
                        ),
                      );
                    },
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
