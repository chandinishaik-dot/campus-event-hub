import 'package:flutter/material.dart';

class EventDetailsScreen extends StatelessWidget {
  final String image;
  final String title;
  final String category;
  final String date;
  final String time;
  final String location;
  final String description;

  const EventDetailsScreen({
    super.key,
    required this.image,
    required this.title,
    required this.category,
    required this.date,
    required this.time,
    required this.location,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Event Details"), centerTitle: true),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            image.isNotEmpty
                ? Image.asset(
                    image,
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: double.infinity,
                    height: 250,
                    color: Colors.grey.shade300,
                    child: const Center(
                      child: Icon(Icons.image, size: 90, color: Colors.grey),
                    ),
                  ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Chip(
                    label: Text(category),
                    backgroundColor: Colors.teal.shade50,
                  ),

                  const SizedBox(height: 20),

                  ListTile(
                    leading: const Icon(Icons.calendar_month),
                    title: Text(date),
                  ),

                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: Text(time),
                  ),

                  ListTile(
                    leading: const Icon(Icons.location_on),
                    title: Text(location),
                  ),

                  const Divider(),

                  const Text(
                    "About Event",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  Text(description, style: const TextStyle(fontSize: 16)),

                  const SizedBox(height: 25),

                  const Text(
                    "Organizer",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  const ListTile(
                    leading: Icon(Icons.school),
                    title: Text("CampusHub Administration"),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Registration Deadline",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  const ListTile(
                    leading: Icon(Icons.event_available),
                    title: Text("Before Event Start Time"),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.app_registration),
                      label: const Text(
                        "Register Now",
                        style: TextStyle(fontSize: 16),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Registered for $title successfully"),
                          ),
                        );
                      },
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
