import 'package:flutter/material.dart';

class LocationDetailScreen extends StatelessWidget {
  final String data;

  const LocationDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Following Slide 70: Use SingleChildScrollView to prevent RenderFlex Overflow
    return Scaffold(
      appBar: AppBar(
        title: const Text("Location Details"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Record Information:",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                data,
                style: const TextStyle(fontSize: 16, fontFamily: 'monospace'),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Note: This data is stored locally in your device's SQLite database.",
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
