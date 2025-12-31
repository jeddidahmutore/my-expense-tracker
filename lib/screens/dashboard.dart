import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'expense_view.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({Key? key}) : super(key: key);

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  late User? _user;

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser; // Get the current logged-in user
  }

  // Fetching the service requests by matching technicianEmail and service_request
  Stream<QuerySnapshot> _fetchServiceRequests() async* {
    if (_user == null) return;

    // Query the assignments table to find the matching service_request for the technician
    QuerySnapshot assignmentSnapshot = await FirebaseFirestore.instance
        .collection('assignments')
        .where('technicianEmail', isEqualTo: _user!.email)
        .get();

    if (assignmentSnapshot.docs.isEmpty) {
      // If no assignment found for this technician, return an empty stream
      return;
    }

    // Collect all the service_request IDs for the matching assignments
    List<String> serviceRequestIds = assignmentSnapshot.docs
        .map((doc) => doc['service_request'].toString())
        .toList();

    // Query the expense table for matching service_request IDs
    yield* FirebaseFirestore.instance
        .collection('expense')
        .where(FieldPath.documentId, whereIn: serviceRequestIds)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: _fetchServiceRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No service requests assigned.'));
          }

          // Group requests by their status
          final pendingRequests = snapshot.data!.docs
              .where((doc) => doc['status'] == 'Pending')
              .toList();
          final inProgressRequests = snapshot.data!.docs
              .where((doc) => doc['status'] == 'In Progress')
              .toList();
          final completedRequests = snapshot.data!.docs
              .where((doc) => doc['status'] == 'Completed')
              .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection('Pending Requests', pendingRequests),
                const SizedBox(height: 10),
                _buildSection('In Progress', inProgressRequests),
                const SizedBox(height: 10),
                _buildSection('Completed', completedRequests),
              ],
            ),
          );
        },
      ),
    );
  }

  // Function to build sections based on status
  Widget _buildSection(String title, List<QueryDocumentSnapshot> requests) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
        ),
        const SizedBox(height: 8),
        if (requests.isEmpty)
          const Text('No requests found for this status'),
        ...requests.map((request) {
          final data = request.data() as Map<String, dynamic>;
          return ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ExpenseView(
                        service_request_id: request.id,
                        category: data['category'],
                        name: data['name'],
                        number: data['number'],
                        time: data['time'],
                        description: data['description'],
                        date: data['date'],
                        image: data['image'],
                        status: data['status'],
                        location: data['location'],)),
                );

              },
              title: Text('${data['name']}'),
              subtitle: Text('${data['category']} - ${data['time']} ${data['date']}'),
              leading: data['image'] == null ? const CircleAvatar(backgroundImage: AssetImage("assets/images/vector-3.png"),)
                  : CircleAvatar(backgroundImage:  NetworkImage(data['image'])),
              trailing: Text('${data['status']}')
          );
        }).toList(),
      ],
    );
  }
}
