import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:telephony/telephony.dart';
// import 'package:flutter_telephony/flutter_telephony.dart';

class ExpenseView extends StatefulWidget {
  const ExpenseView({
    super.key,
    required this.service_request_id,
    required this.category,
    required this.name,
    required this.number,
    required this.time,
    required this.description,
    required this.date,
    required this.image,
    required this.location,
    required this.status,
  });

  final String service_request_id;
  final String category;
  final String name;
  final String number;
  final String time;
  final String description;
  final String date;
  final String image;
  final String location;
  final String status;

  @override
  State<ExpenseView> createState() => _ExpenseViewState();
}

class _ExpenseViewState extends State<ExpenseView> {
  final _firestore = FirebaseFirestore.instance;
  late Future<QuerySnapshot> _futureSnapshot;
  bool _isUpdating = false; // Loader flag
  bool _isAssigned = false;

  Future<void> _requestSmsPermission() async {
    final Telephony telephony = Telephony.instance;
    bool? isGranted = await telephony.requestPhoneAndSmsPermissions;


    if (!isGranted!) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('SMS permission is required to send messages.'),
        ),
      );
    }
  }
  @override
  void initState() {
    super.initState();
    _requestSmsPermission();
    _checkAssignmentAndShowSendMessageButton();
    _checkAssignment();
    _futureSnapshot = getSource(); // Initializing the Future with data source.
  }

  // Function to check if the user is assigned to the service request
  Future<void> _checkAssignment() async {
    var currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      // Check if the user is assigned to this service request
      QuerySnapshot assignmentSnapshot = await _firestore
          .collection('assignments')
          .where('technicianEmail', isEqualTo: currentUser.email)
          .where('service_request', isEqualTo: widget.service_request_id)
          .get();

      if (assignmentSnapshot.docs.isNotEmpty) {
        // If assigned, update the flag
        setState(() {
          _isAssigned = true;
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuerySnapshot>(
      future: _futureSnapshot,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('${snapshot.error}');
        } else if (snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                widget.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    String shareContent = '''
                    Name: ${widget.name}
                    Category: ${widget.category}
                    Date: ${widget.date}
                    Time: ${widget.time}
                    Description: ${widget.description}
                    Status: ${widget.status}
                    Location: ${widget.location}
               
                    Check out the image here: ${widget.image}
                    ''';
                    Share.share(shareContent, subject: 'Expense Details');
                  },
                  icon: const Icon(Icons.share),
                ),
                PopupMenuButton(
                  icon: const Icon(Icons.more_vert),
                  itemBuilder: (BuildContext context) {
                    return <PopupMenuEntry>[
                      PopupMenuItem(
                        child: const Text('Assign'),
                        onTap: () async {
                          // Call the method to check the role and show the form if the user is a manager
                          await _checkAndShowAssignDialog(context);
                        },
                      ),
                    ];
                  },
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Section
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          widget.image,
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Expense Details
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Name and Status
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  widget.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () =>
                                      _checkAssignmentAndShowStatusDialog(
                                          context),
                                  child: _statusChip(widget.status),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Category, Date, Time
                            Row(
                              children: [
                                const Icon(Icons.category, color: Colors.grey),
                                const SizedBox(width: 5),
                                Text(
                                  widget.category,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Spacer(),
                                Icon(Icons.calendar_today, color: Colors.grey),
                                const SizedBox(width: 5),
                                Text(
                                  '${widget.date} - ${widget.time}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(Icons.phone, color: Colors.grey),
                                const SizedBox(width: 5),
                                Text(
                                  'Number: ${widget.number}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Location
                            Row(
                              children: [
                                const Icon(Icons.location_pin,
                                    color: Colors.grey),
                                const SizedBox(width: 5),
                                Text(
                                  'Location: ${widget.location}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Description
                            const Text(
                              'Description:',
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              widget.description,
                              style: const TextStyle(
                                fontSize: 12,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Button to send message
                    if(_isAssigned)
                    ElevatedButton(
                      onPressed: _showSendMessageFormDialog,
                      child: const Text('Send Message'),
                    )
                  ],
                ),
              ),
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          ),
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  // Function to get data source.
  Future<QuerySnapshot> getSource() async {
    try {
      QuerySnapshot qs = await _firestore
          .collection('expense')
          .orderBy('title')
          .get(const GetOptions(source: Source.server));

      if (qs.docs.isEmpty) {
        return _firestore
            .collection('expense')
            .orderBy('title')
            .get(const GetOptions(source: Source.server));
      }
      return qs;
    } catch (_) {
      return _firestore
          .collection('expense')
          .orderBy('title')
          .get(const GetOptions(source: Source.server));
    }
  }

  Future<void> _checkAndShowAssignDialog(BuildContext context) async {
    // Get the current logged-in user's email
    var currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      // Fetch the current user's role from Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      String userRole = userDoc['role'];

      // Check if the logged-in user is a Manager
      if (userRole == 'Manager') {
        // Show the dialog to assign the expense to a technician
        await _showAssignFormDialog(context);
      } else {
        // Show a message indicating the user does not have permission
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'You do not have permission to assign this service request.'),
          ),
        );
      }
    }
  }

  Future<void> _showAssignFormDialog(BuildContext context) async {
    String? selectedTechnicianEmail;
    String selectedTechnicianId = '';

    // Fetch all users with the role of 'Technician'
    List<Map<String, String>> technicians = [];
    await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'Technician')
        .get()
        .then((snapshot) {
      snapshot.docs.forEach((doc) {
        technicians.add({
          'id': doc.id,
          'email': doc.data()['email'],
        });
      });
    });

    // Show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Assign Service to a Technician'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<String>(
                    hint: const Text('Select Technician'),
                    value: selectedTechnicianEmail,
                    items: technicians.map((technician) {
                      return DropdownMenuItem<String>(
                        value: technician['email'],
                        child: Text(technician['email']!),
                        onTap: () {
                          selectedTechnicianId = technician['id']!;
                        },
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        selectedTechnicianEmail = newValue!;
                      });
                    },
                    isExpanded: true,
                  ),
                ],
              );
            },
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                if (selectedTechnicianId.isNotEmpty) {
                  // Assign the expense to the selected technician
                  await FirebaseFirestore.instance
                      .collection('assignments')
                      .add({
                    'service_request':
                        widget.service_request_id, // The expense ID
                    'technicianEmail':
                        selectedTechnicianEmail, // The technician's email
                    'assignedAt': Timestamp.now(), // The assignment time
                  });

                  Navigator.of(context).pop();

                  // Show a success message
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Expense assigned successfully!'),
                    ),
                  );
                }
              },
              child: const Text('Submit'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  // Function to check assignment and show status dialog
  Future<void> _checkAssignmentAndShowStatusDialog(BuildContext context) async {
    var currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      // Check if the user is assigned to this service request
      QuerySnapshot assignmentSnapshot = await _firestore
          .collection('assignments')
          .where('technicianEmail', isEqualTo: currentUser.email)
          .where('service_request', isEqualTo: widget.service_request_id)
          .get();

      if (assignmentSnapshot.docs.isNotEmpty) {
        // If assigned, show the status update dialog
        await _showStatusUpdateDialog(context);
      } else {
        // If not assigned, show a message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You are not assigned to this service request.'),
          ),
        );
      }
    }
  }

  // ...........................................................................
  Future<void> _checkAssignmentAndShowSendMessageButton() async {
    var currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      // Check if the user is assigned to this service request
      QuerySnapshot assignmentSnapshot = await _firestore
          .collection('assignments')
          .where('technicianEmail', isEqualTo: currentUser.email)
          .where('service_request', isEqualTo: widget.service_request_id)
          .get();

      // If assigned, show the "Send Message" button
      if (assignmentSnapshot.docs.isNotEmpty) {
        setState(() {
          // Enable the button if the user is assigned
          _showSendMessageButton = true;
        });
      } else {
        setState(() {
          _showSendMessageButton = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You are not assigned to this service request.'),
          ),
        );
      }
    }
  }

// State variable to control visibility of the button
  bool _showSendMessageButton = false;


// Function to show the message form dialog
  Future<void> _showSendMessageFormDialog() async {
    final TextEditingController _requestController =
        TextEditingController(text: widget.number);
    String _selectedStatus = 'On my way';

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Send Message'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Service Request ID (read-only)
              TextField(
                controller: _requestController,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  enabled: false,
                ),
              ),
              const SizedBox(height: 10),

              // Select Status Dropdown
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                items: const [
                  DropdownMenuItem(
                    value: 'On my way',
                    child: Text('On my way'),
                  ),
                  DropdownMenuItem(
                    value: 'Service completed',
                    child: Text('Service completed'),
                  ),
                  DropdownMenuItem(
                    value: 'Issue encountered',
                    child: Text('Issue encountered'),
                  ),
                ],
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedStatus = newValue!;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Status Update',
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Handle SMS sending
                await _sendSmsToClient(_selectedStatus);
                Navigator.of(context).pop();
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );
  }

// Function to send SMS to the client
  Future<void> _sendSmsToClient(String status) async {
    String message =
        'Service Request #${widget.service_request_id} update: $status.';


    // Initialize Telephony
    final Telephony telephony = Telephony.instance;

    // Send SMS
    await telephony.sendSms(to: widget.number, message: message).then((value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Message sent: $status'),
        ),
      );
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send message: $error'),
        ),
      );
    });
  }

  //............................................................................
  // Show a dialog to update the status of the service request
  Future<void> _showStatusUpdateDialog(BuildContext context) async {
    String? selectedStatus;
    List<String> statusOptions = ['In Progress', 'Completed'];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title: const Text('Update Status'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<String>(
                    hint: const Text('Select Status'),
                    value: selectedStatus,
                    items: statusOptions.map((String status) {
                      return DropdownMenuItem<String>(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        selectedStatus = newValue;
                      });
                    },
                    isExpanded: true,
                  ),
                ],
              ),
              actions: [
                if (_isUpdating)
                  const CircularProgressIndicator() // Show loader if updating
                else
                  ElevatedButton(
                    onPressed: () async {
                      if (selectedStatus != null) {
                        setState(() {
                          _isUpdating = true;
                        });
                        // Call function to update the status in Firestore
                        await _updateExpenseStatus(selectedStatus!);

                        Navigator.of(context).pop();

                        // Show a success message
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Status updated to $selectedStatus'),
                          ),
                        );
                      }
                    },
                    child: const Text('Submit'),
                  ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Update the status of the expense in Firestore
  Future<void> _updateExpenseStatus(String newStatus) async {
    try {
      await _firestore
          .collection('expense')
          .doc(widget.service_request_id) // Reference the specific document
          .update({'status': newStatus}); // Update the status field
    } catch (e) {
      print('Error updating status: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update status. Please try again.'),
        ),
      );
    } finally {
      setState(() {
        _isUpdating = false; // Reset loader state
      });
    }
  }

  // Status chip widget (with click functionality)
  Widget _statusChip(String status) {
    Color color;
    if (status.toLowerCase() == 'completed') {
      color = Colors.green;
    } else if (status.toLowerCase() == 'pending') {
      color = Colors.orange;
    } else {
      color = Colors.red;
    }
    return Chip(
      label: Text(
        status,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: color,
    );
  }
}
