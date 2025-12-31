import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _firestore = FirebaseFirestore.instance;
  late Future<QuerySnapshot> _futureSnapshot;

  @override
  void initState() {
    super.initState();
    _futureSnapshot = getAnalyticsData(); // Fetch analytics data from Firestore.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<QuerySnapshot>(
        future: _futureSnapshot,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading data'));
          } else if (snapshot.hasData) {
            // Prepare data for charts
            final docs = snapshot.data!.docs;

            List<_RequestData> requestData = [];
            List<_ResponseTimeData> responseTimeData = [];
            Map<String, int> serviceTypeCounts = {};

            for (var doc in docs) {
              // For line chart: requests over time
              // requestData.add(_RequestData(
              //   DateFormat('MM/dd').format((doc['date'] as Timestamp).toDate()),
              //   doc['status'],
              // ));
              //
              // // For bar chart: response time
              // responseTimeData.add(_ResponseTimeData(
              //   DateFormat('MM/dd').format((doc['date'] as Timestamp).toDate()),
              //   doc['time'],
              // ));

              // For pie chart: service types
              String serviceType = doc['category'];
              if (serviceTypeCounts.containsKey(serviceType)) {
                serviceTypeCounts[serviceType] =
                    serviceTypeCounts[serviceType]! + 1;
              } else {
                serviceTypeCounts[serviceType] = 1;
              }
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Line chart for the number of requests over time
                  const Text('Requests Over Time'),
                  SfCartesianChart(
                    primaryXAxis: CategoryAxis(),
                    title: ChartTitle(text: 'Requests Completed Over Time'),
                    tooltipBehavior: TooltipBehavior(enable: true),
                    series: <CartesianSeries<dynamic, dynamic>>[
                      LineSeries<_RequestData, String>(
                        dataSource: requestData,
                        xValueMapper: (_RequestData data, _) => data.date,
                        yValueMapper: (_RequestData data, _) =>
                        data.requestsCompleted,
                        name: 'Requests',
                        dataLabelSettings:
                        const DataLabelSettings(isVisible: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Bar chart for average response time
                  const Text('Average Response Time'),
                  SfCartesianChart(
                    primaryXAxis: CategoryAxis(),
                    title: ChartTitle(text: 'Average Response Time (in seconds)'),
                    tooltipBehavior: TooltipBehavior(enable: true),
                    series: <CartesianSeries<dynamic, dynamic>>[
                      BarSeries<_ResponseTimeData, String>(
                        dataSource: responseTimeData,
                        xValueMapper: (_ResponseTimeData data, _) => data.date,
                        yValueMapper: (_ResponseTimeData data, _) =>
                        data.responseTime,
                        name: 'Response Time',
                        dataLabelSettings:
                        const DataLabelSettings(isVisible: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Pie chart for service types distribution
                  const Text('Service Types Distribution'),
                  SfCircularChart(
                    title: ChartTitle(text: 'Service Types Requested'),
                    legend: Legend(isVisible: true),
                    series: <PieSeries<dynamic, dynamic>>[
                      PieSeries<_ServiceTypeData, String>(
                        dataSource: serviceTypeCounts.entries
                            .map((entry) =>
                            _ServiceTypeData(entry.key, entry.value))
                            .toList(),
                        xValueMapper: (_ServiceTypeData data, _) =>
                        data.serviceType,
                        yValueMapper: (_ServiceTypeData data, _) => data.count,
                        dataLabelMapper: (_ServiceTypeData data, _) =>
                        '${data.serviceType}: ${data.count}',
                        dataLabelSettings:
                        const DataLabelSettings(isVisible: true),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  // Function to fetch data from Firestore
  Future<QuerySnapshot> getAnalyticsData() async {
    return await _firestore
        .collection('expense')
        .orderBy('date')
        .get(const GetOptions(source: Source.server));
  }
}

// Class to store data for requests over time
class _RequestData {
  _RequestData(this.date, this.requestsCompleted);
  final String date;
  final int requestsCompleted;
}

// Class to store data for response time over time
class _ResponseTimeData {
  _ResponseTimeData(this.date, this.responseTime);
  final String date;
  final int responseTime; // in seconds
}

// Class to store data for service types
class _ServiceTypeData {
  _ServiceTypeData(this.serviceType, this.count);
  final String serviceType;
  final int count;
}
