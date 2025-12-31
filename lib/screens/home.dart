// Importing necessary packages and files.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/screens/expense_view.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/edit_expense.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {

  // Creating an instance of FirebaseFirestore.
  final _firestore = FirebaseFirestore.instance;

  // Future to hold the query snapshot.
  late Future<QuerySnapshot> _futureSnapshot;

  @override
  void initState() {
    super.initState();
    _futureSnapshot = getSource(); // Initializing the Future with data source.
  }

  @override
  Widget build(BuildContext context) {
    return  Material(
      child:Scaffold(body: _buildDocs()), // Building the UI.
    );
  }

  Widget _buildDocs() {
    return FutureBuilder<QuerySnapshot>(
      future: _futureSnapshot,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Data Not Available'));
        } else if (snapshot.hasData) {
          final docs = snapshot.data!.docs;

          return ListView.separated(
            scrollDirection: Axis.vertical,
            itemCount: docs.length,
            itemBuilder: (BuildContext context, index) {
              final data = docs;

              return Dismissible(
                key: ValueKey(docs[index]),

                onDismissed: (DismissDirection direction) {

                  // Your deletion logic goes here.
                },
                confirmDismiss: (DismissDirection direction) async {
                  if (direction == DismissDirection.endToStart) {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text('Are you sure you want to delete?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                _firestore.collection("expense").doc(data[index].id).delete().then(
                                      (doc) => print("Document deleted"),
                                  onError: (e) => print("Error updating document $e"),
                                );
                                Navigator.pop(context, true);
                              }  ,
                              child: const Text('Yes'),
                            )
                          ],
                        );
                      },
                    );
                    return confirmed;
                  }else{
                    //   Edit Function goes here
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => EditExpense(
                            expenseId: data[index].id,
                            category: data[index]['category'],
                            name: data[index]['name'],
                            time: data[index]['time'],
                            description: data[index]['description'],
                            date: data[index]['date'],
                            image: data[index]['image'],
                            location: data[index]['location'],
                        ),
                        fullscreenDialog: true,
                      ),
                    );
                  }

                },
                background: Container(
                  alignment: Alignment.centerLeft,
                  color: Colors.green,
                  child:  const Icon(Icons.check, color: Colors.white,),

                ),
                secondaryBackground: Container(
                  alignment: Alignment.centerRight,
                  color: Colors.red,
                  child: const Icon(Icons.delete, color: Colors.white,),
                ),
                child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ExpenseView(
                                service_request_id: data[index].id,
                                category: data[index]['category'],
                                name: data[index]['name'],
                                number: data[index]['number'],
                                time: data[index]['time'],
                                description: data[index]['description'],
                                date: data[index]['date'],
                                image: data[index]['image'],
                                status: data[index]['status'],
                                location: data[index]['location'],)),
                      );

                    },
                    title: Text('${data[index]['name']}'),
                    subtitle: Text('${data[index]['category']} - ${data[index]['time']} ${data[index]['date']}'),
                    leading: data[index]['image'] == null ? const CircleAvatar(backgroundImage: AssetImage("assets/images/vector-3.png"),)
                        : CircleAvatar(backgroundImage:  NetworkImage(data[index]['image'])),
                    trailing: Text('${data[index]['status']}')
                ),
              );

            },
            separatorBuilder: (context, index) {
              return const Divider(
                thickness: 0.1,
              );
            },
          );
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Future<QuerySnapshot> getSource() async {
    try {
      QuerySnapshot qs = await _firestore
          .collection('expense')
          .orderBy('date')
          .get(const GetOptions(source: Source.server));

      if (qs.docs.isEmpty) {
        return _firestore
            .collection('expense')
            .orderBy('date')
            .get(const GetOptions(source: Source.cache));
      }
      return qs;
    } catch (_) {
      return _firestore
          .collection('expense')
          .orderBy('date')
          .get(const GetOptions(source: Source.cache));
    }
  }
}
