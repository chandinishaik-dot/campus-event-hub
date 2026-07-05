// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import '../screens/event_details_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventCard extends StatefulWidget {
  final String image;
  final String title;
  final String category;
  final String date;
  final String time;
  final String location;
  final String description;

  const EventCard({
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
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  bool isLoading = false;

  Future<void> registerForEvent() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => isLoading = true);

    try {
      // Find the event document
      final eventQuery = await FirebaseFirestore.instance
          .collection('events')
          .where('title', isEqualTo: widget.title)
          .where('date', isEqualTo: widget.date)
          .limit(1)
          .get();

      if (eventQuery.docs.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Event not found")));
        return;
      }

      final eventDoc = eventQuery.docs.first;

      final eventId = eventDoc.id;

      // Check whether already registered
      final registrationRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('myEvents')
          .doc(eventId);

      final already = await registrationRef.get();

      if (already.exists) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Already Registered")));
        return;
      }

      //---------------------------------------------------
      // Save in student's My Events
      //---------------------------------------------------

      await registrationRef.set({
        "eventId": eventId,
        "title": widget.title,
        "category": widget.category,
        "date": widget.date,
        "time": widget.time,
        "location": widget.location,
        "image": widget.image,
        "registeredAt": FieldValue.serverTimestamp(),
      });

      //---------------------------------------------------
      // Increase registration count
      //---------------------------------------------------

      final current = int.tryParse(eventDoc["registrations"].toString()) ?? 0;

      await eventDoc.reference.update({
        "registrations": (current + 1).toString(),
      });

      //---------------------------------------------------
      // Notification for Faculty
      //---------------------------------------------------

      await FirebaseFirestore.instance.collection("notifications").add({
        "eventId": eventId,
        "eventTitle": widget.title,
        "studentId": user.uid,
        "message": "${user.email} registered for ${widget.title}",
        "time": FieldValue.serverTimestamp(),
        "read": false,
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Registered Successfully")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Registration Failed")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EventDetailsScreen(
                image: widget.image,
                title: widget.title,
                category: widget.category,
                date: widget.date,
                time: widget.time,
                location: widget.location,
                description: widget.description,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
              child: widget.image.isNotEmpty
                  ? Image.asset(
                      widget.image,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 150,
                      width: double.infinity,
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(Icons.image, size: 60, color: Colors.grey),
                      ),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    widget.category,
                    style: const TextStyle(
                      color: Color(0xFF1E3A8A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(widget.date),
                  Text(widget.time),
                  const SizedBox(height: 5),
                  Text(widget.location),

                  const SizedBox(height: 8),

                  Text(
                    widget.description,
                    style: const TextStyle(color: Color(0xFF1E3A8A)),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : registerForEvent,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF8FAFC),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text("Register"),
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
