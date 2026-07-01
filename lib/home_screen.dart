import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:permission_handler/permission_handler.dart';
import 'map_screen.dart';
import 'weather_screen.dart';
import 'ranking_screen.dart';
import 'search_screen.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Use try-catch blocks to prevent crashes if Firebase is missing
  FirebaseAuth? get _auth {
    try { return FirebaseAuth.instance; } catch (e) { return null; }
  }
  FirebaseFirestore? get _db {
    try { return FirebaseFirestore.instance; } catch (e) { return null; }
  }

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    await [Permission.location].request();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth?.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("EcoRoute Madrid"),
        backgroundColor: Colors.green,
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        // Only stream if we have a real user and DB
        stream: (user != null && _db != null) 
            ? _db!.collection("users").doc(user.uid).snapshots()
            : const Stream.empty(),
        builder: (context, snapshot) {
          int points = 0;
          int streak = 0;
          String level = "Eco-Conscious";

          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            points = data['totalPoints'] ?? 0;
            streak = data['streakCount'] ?? 0;
            level = data['level'] ?? "Eco-Conscious";
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.green,
                  child: Icon(Icons.person, size: 60, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  user?.email ?? "Guest User", 
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                ),
                Text(
                  user == null ? "Running in Offline Mode" : level, 
                  style: TextStyle(color: user == null ? Colors.orange : Colors.green, fontWeight: FontWeight.w500)
                ),
                const SizedBox(height: 30),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatCard("Streak", "$streak Days", Icons.local_fire_department, Colors.orange),
                    _buildStatCard("Points", "$points", Icons.stars, Colors.amber),
                  ],
                ),
                
                const SizedBox(height: 30),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Community Features", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 10),
                _buildMenuTile(context, "Community Chat", "Chat with other recyclers", Icons.chat, Colors.green, const ChatScreen()),
                _buildMenuTile(context, "Interactive Map", "Find bins & earn points", Icons.map, Colors.blue, const MapScreen()),
                _buildMenuTile(context, "Weather Forecast", "Check campus conditions", Icons.wb_sunny, Colors.orange, const WeatherScreen()),
                _buildMenuTile(context, "Leaderboard", "See top recyclers", Icons.leaderboard, Colors.purple, const RankingScreen()),
                _buildMenuTile(context, "Waste Sorting Guide", "How to sort waste", Icons.search, Colors.teal, const SearchScreen()),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, String title, String sub, IconData icon, Color color, Widget screen) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      ),
    );
  }
}
