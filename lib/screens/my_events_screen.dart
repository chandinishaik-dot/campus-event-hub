// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyEventsScreen extends StatelessWidget {
  const MyEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("Please login first")));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("My Events")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('myEvents')
            .orderBy('registeredAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No events registered"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index];

              return Dismissible(
                key: Key(data.id),
                direction: DismissDirection.endToStart,

                background: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  padding: const EdgeInsets.only(right: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 62, 169, 231),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),

                onDismissed: (direction) async {
                  final eventId = data['eventId'];

                  // Delete from My Events
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .collection('myEvents')
                      .doc(data.id)
                      .delete();

                  // Decrease registration count
                  final eventRef = FirebaseFirestore.instance
                      .collection('events')
                      .doc(eventId);

                  final eventDoc = await eventRef.get();

                  if (eventDoc.exists) {
                    final current =
                        int.tryParse(eventDoc['registrations'].toString()) ?? 0;

                    await eventRef.update({
                      'registrations': (current > 0 ? current - 1 : 0)
                          .toString(),
                      'cancelledRegistrations': FieldValue.increment(1),
                    });
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Event Cancelled")),
                  );
                },

                child: Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        // EVENT TITLE
                        Expanded(
                          child: Text(
                            data['title'] ?? '',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        // CANCEL BUTTON (ONLY CONTROL VISIBLE)
                        TextButton(
                          onPressed: () async {
                            final eventId = data['eventId'];

                            // Delete from My Events
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(user.uid)
                                .collection('myEvents')
                                .doc(data.id)
                                .delete();

                            // Decrease registration count
                            final eventRef = FirebaseFirestore.instance
                                .collection('events')
                                .doc(eventId);

                            final eventDoc = await eventRef.get();

                            if (eventDoc.exists) {
                              final current =
                                  int.tryParse(
                                    eventDoc['registrations'].toString(),
                                  ) ??
                                  0;

                              await eventRef.update({
                                'registrations': (current > 0 ? current - 1 : 0)
                                    .toString(),
                              });
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Event Cancelled")),
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: const Color.fromARGB(
                              255,
                              62,
                              169,
                              231,
                            ),
                          ),
                          child: const Text("Cancel"),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
