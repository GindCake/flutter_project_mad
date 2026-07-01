import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'database_helper.dart';
import 'models.dart';
import 'location_detail_screen.dart';

class LocationListScreen extends StatefulWidget {
  const LocationListScreen({super.key});

  @override
  State<LocationListScreen> createState() => _LocationListScreenState();
}

class _LocationListScreenState extends State<LocationListScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _showLogins = false; // Toggle between Path records and Login events

  Future<void> _exportToCsv() async {
    final locations = await _dbHelper.getAllLocations();
    final logins = await _dbHelper.getLoginHistory();
    
    if (locations.isEmpty && logins.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No data to export.")),
        );
      }
      return;
    }

    try {
      final directory = await getApplicationDocumentsDirectory();
      String csvData = "";
      String fileName = "";

      if (_showLogins) {
        csvData = "ID;Timestamp;Latitude;Longitude;UserID;Email\n";
        for (var log in logins) {
          csvData += "${log.id};${log.timestamp};${log.latitude};${log.longitude};${log.userId};${log.email}\n";
        }
        fileName = "login_history.csv";
      } else {
        csvData = "ID;Timestamp;Latitude;Longitude;Altitude;UserID\n";
        for (var loc in locations) {
          csvData += "${loc.id};${loc.timestamp};${loc.latitude};${loc.longitude};${loc.altitude};${loc.userId}\n";
        }
        fileName = "location_history.csv";
      }

      final path = "${directory.path}/$fileName";
      final file = File(path);
      await file.writeAsString(csvData);

      await Share.shareXFiles([XFile(path)], text: 'My EcoRoute History Export');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Export failed: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_showLogins ? "Login History" : "Path Records"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: Icon(_showLogins ? Icons.map : Icons.security),
            onPressed: () => setState(() => _showLogins = !_showLogins),
            tooltip: _showLogins ? "Show Path Records" : "Show Login History",
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _exportToCsv,
            tooltip: "Export to CSV",
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Clear History"),
                  content: const Text("Are you sure you want to delete ALL local records (Paths & Logins)?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text("Delete All"),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await _dbHelper.deleteAll();
                setState(() {});
              }
            },
            tooltip: "Clear All",
          )
        ],
      ),
      body: FutureBuilder(
        future: _showLogins ? _dbHelper.getLoginHistory() : _dbHelper.getAllLocations(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_showLogins ? Icons.lock_open : Icons.location_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    _showLogins ? "No login events recorded." : "No locations recorded yet.",
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data as List;
          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final item = data[index];
              
              if (item is LoginEvent) {
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  color: Colors.blue.shade50,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Icon(Icons.login, color: Colors.white),
                    ),
                    title: Text("Login: ${item.email}"),
                    subtitle: Text("${item.timestamp}\nLoc: ${item.latitude.toStringAsFixed(3)}, ${item.longitude.toStringAsFixed(3)}"),
                    isThreeLine: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LocationDetailScreen(
                            data: "EVENT: LOGIN\n"
                                  "User: ${item.email}\n"
                                  "User ID: ${item.userId}\n"
                                  "Time: ${item.timestamp}\n"
                                  "Latitude: ${item.latitude}\n"
                                  "Longitude: ${item.longitude}",
                          ),
                        ),
                      );
                    },
                  ),
                );
              } else if (item is LocationEntity) {
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.green,
                      child: Icon(Icons.location_on, color: Colors.white),
                    ),
                    title: Text("Path Point: ${item.latitude.toStringAsFixed(4)}, ${item.longitude.toStringAsFixed(4)}"),
                    subtitle: Text("${item.timestamp}\nAlt: ${item.altitude.toStringAsFixed(1)}m"),
                    isThreeLine: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LocationDetailScreen(
                            data: "EVENT: PATH RECORD\n"
                                  "User ID: ${item.userId}\n"
                                  "Timestamp: ${item.timestamp}\n"
                                  "Latitude: ${item.latitude}\n"
                                  "Longitude: ${item.longitude}\n"
                                  "Altitude: ${item.altitude}m",
                          ),
                        ),
                      );
                    },
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          );
        },
      ),
    );
  }
}
