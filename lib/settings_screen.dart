import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'reward_manager.dart';
import 'models.dart';
import 'logger.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  FirebaseAuth? _auth;
  FirebaseFirestore? _db;
  final RewardManager _rewardManager = RewardManager();
  bool _isFirebaseReady = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  void _initialize() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        setState(() {
          _auth = FirebaseAuth.instance;
          _db = FirebaseFirestore.instance;
          _isFirebaseReady = true;
        });
      } catch (e) {
        Logger.error("SettingsScreen init failed", e);
      }
    });
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _auth?.signOut();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Successfully logged out"), behavior: SnackBarBehavior.floating),
          );
        }
        Logger.log("User signed out successfully");
      } catch (e) {
        Logger.error("Sign out failed", e);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Logout failed: $e"), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isFirebaseReady || _auth == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = _auth!.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text("Not logged in")));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings & Rewards"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showRewardsGuide(context),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
            tooltip: "Logout",
          )
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _db!.collection("users").doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          int points = 0;
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            points = data['totalPoints'] ?? 0;
          }

          final tier = _rewardManager.calculateUserTier(points);
          int pointsToNext = 0;
          if (tier.levelNumber == 1) pointsToNext = 151 - points;
          else if (tier.levelNumber == 2) pointsToNext = 501 - points;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.green,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(user.email ?? "Guest User", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (user.isAnonymous)
                  const Text("(Guest Mode - Data will not persist)", style: TextStyle(color: Colors.orange, fontSize: 12)),
                const Divider(height: 40),
                
                _buildInfoRow("Total Points", "$points pts"),
                _buildInfoRow("Current Level", tier.name),
                _buildInfoRow("Reward Status", "${tier.discount} Discount"),
                
                const SizedBox(height: 20),
                LinearProgressIndicator(
                  value: points / tier.maxPoints,
                  backgroundColor: Colors.grey[300],
                  color: Colors.green,
                  minHeight: 10,
                ),
                const SizedBox(height: 8),
                Text(
                  tier.levelNumber < 3 
                    ? "$pointsToNext pts to next level" 
                    : "Maximum level reached!",
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
                
                const SizedBox(height: 40),
                const Text("Your Reward QR Code", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.qr_code_2, size: 100),
                      Text(tier.name, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                      const Text("REWARD QR", style: TextStyle(color: Colors.blue)),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout),
                  label: const Text("Logout"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[50],
                    foregroundColor: Colors.red,
                    elevation: 0,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
        ],
      ),
    );
  }

  void _showRewardsGuide(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Rewards Guide", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const ListTile(leading: Icon(Icons.star, color: Colors.amber), title: Text("Level 1: 5% Discount (0-150 pts)")),
              const ListTile(leading: Icon(Icons.star, color: Colors.blue), title: Text("Level 2: 10% Discount (151-500 pts)")),
              const ListTile(leading: Icon(Icons.star, color: Colors.purple), title: Text("Level 3: 15% Discount (501+ pts)")),
              const SizedBox(height: 16),
              const Text("Earn points by recycling at designated bins on campus! Every bin counts towards a cleaner campus.", textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text("Close"),
              ),
            ],
          ),
        );
      },
    );
  }
}
