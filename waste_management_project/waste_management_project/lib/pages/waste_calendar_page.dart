import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/custom_appbar.dart';
import 'package:intl/intl.dart';

class WasteCalendarPage extends StatefulWidget {
  @override
  _WasteCalendarPageState createState() => _WasteCalendarPageState();
}

class _WasteCalendarPageState extends State<WasteCalendarPage> {
  DateTime _selectedMonth = DateTime.now();

  // 📌 Get start and end of month
  DateTime get startOfMonth =>
      DateTime(_selectedMonth.year, _selectedMonth.month, 1);
  DateTime get endOfMonth =>
      DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);

  // 📌 Fetch monthly data from Firestore
  Stream<QuerySnapshot> _getMonthlyReports(String collection) {
    return FirebaseFirestore.instance
        .collection(collection)
        .where("timestamp", isGreaterThanOrEqualTo: startOfMonth)
        .where("timestamp", isLessThanOrEqualTo: endOfMonth)
        .orderBy("timestamp", descending: true)
        .snapshots();
  }

  // 📌 Month Picker
  Future<void> _pickMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
      helpText: "Select Month",
    );
    if (picked != null) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month, 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar("Waste Calendar"),
      body: Column(
        children: [
          // 🔽 Month Selector
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat.yMMM().format(_selectedMonth),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () => _pickMonth(context),
                  icon: Icon(Icons.calendar_month),
                  label: Text("Change Month"),
                ),
              ],
            ),
          ),

          Expanded(
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    labelColor: Colors.green,
                    unselectedLabelColor: Colors.grey,
                    tabs: [
                      Tab(text: "Leakage Reports"),
                      Tab(text: "Pickup Requests"),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // 📌 Leakage Reports Tab
                        StreamBuilder<QuerySnapshot>(
                          stream: _getMonthlyReports("leakage_reports"),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return Center(child: CircularProgressIndicator());
                            }
                            if (snapshot.data!.docs.isEmpty) {
                              return Center(child: Text("No reports this month"));
                            }
                            return ListView(
                              children: snapshot.data!.docs.map((doc) {
                                final data =
                                    doc.data() as Map<String, dynamic>;
                                return Card(
                                  margin: EdgeInsets.all(8),
                                  child: ListTile(
                                    leading: Icon(Icons.warning,
                                        color: Colors.red),
                                    title: Text(data["problemType"] ?? ""),
                                    subtitle: Text(
                                        "${data["address"] ?? ""}\n${data["description"] ?? ""}"),
                                    trailing: Text(
                                      data["timestamp"] != null
                                          ? DateFormat("d MMM")
                                              .format(data["timestamp"].toDate())
                                          : "",
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),

                        // 📌 Pickup Requests Tab
                        StreamBuilder<QuerySnapshot>(
                          stream: _getMonthlyReports("pickup_requests"),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return Center(child: CircularProgressIndicator());
                            }
                            if (snapshot.data!.docs.isEmpty) {
                              return Center(
                                  child: Text("No pickup requests this month"));
                            }
                            return ListView(
                              children: snapshot.data!.docs.map((doc) {
                                final data =
                                    doc.data() as Map<String, dynamic>;
                                return Card(
                                  margin: EdgeInsets.all(8),
                                  child: ListTile(
                                    leading: Icon(Icons.delete_outline,
                                        color: Colors.blue),
                                    title: Text(data["wasteType"] ?? "Pickup"),
                                    subtitle: Text(
                                        "${data["address"] ?? ""}\n${data["description"] ?? ""}"),
                                    trailing: Text(
                                      data["timestamp"] != null
                                          ? DateFormat("d MMM")
                                              .format(data["timestamp"].toDate())
                                          : "",
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
