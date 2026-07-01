import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models.dart';
import 'database_helper.dart';

class RewardManager {
  // Use getters to prevent accessing Firebase before initialization
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  UserTier calculateUserTier(int points) {
    if (points <= 150) {
      return UserTier(name: "Eco-Conscious", discount: "5%", minPoints: 0, maxPoints: 150, levelNumber: 1);
    } else if (points <= 500) {
      return UserTier(name: "Eco-Warrior", discount: "10%", minPoints: 151, maxPoints: 500, levelNumber: 2);
    } else {
      return UserTier(name: "Planet Guardian", discount: "15%", minPoints: 501, maxPoints: 1000, levelNumber: 3);
    }
  }

  int getPointsForBin(BinType type) {
    switch (type) {
      case BinType.BATTERY:
      case BinType.E_WASTE: return 15;
      case BinType.PLASTIC: return 10;
      case BinType.GLASS: return 7;
      case BinType.PAPER: return 5;
      case BinType.ORGANIC: return 3;
    }
  }

  Future<void> updatePoints({
    required BinType binType,
    required Function(int pointsEarned, int newTotal, int pointsToNext, int streak, bool isDoubled) onComplete,
    required Function(String error) onError,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        onError("Please sign in to earn points.");
        return;
      }

      final userRef = _db.collection("users").doc(user.uid);
      final snapshot = await userRef.get();
      
      int currentPoints = 0;
      int currentStreak = 0;
      Timestamp? lastDate;

      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        currentPoints = data['totalPoints'] ?? 0;
        currentStreak = data['streakCount'] ?? 0;
        lastDate = data['lastRecycleDate'];
      }

      final now = Timestamp.now();
      bool isDoubled = false;

      // Streak logic
      if (lastDate != null) {
        if (_isConsecutiveDay(lastDate, now)) {
          currentStreak++;
        } else if (!_isSameDay(lastDate, now)) {
          currentStreak = 1;
        }
      } else {
        currentStreak = 1;
      }

      int pointsToAdd = getPointsForBin(binType);
      if (currentStreak >= 5) {
        pointsToAdd *= 2;
        isDoubled = true;
      }

      final newTotal = currentPoints + pointsToAdd;
      final tier = calculateUserTier(newTotal);
      
      int pointsToNext = (tier.levelNumber < 3) ? (tier.maxPoints + 1 - newTotal) : 0;

      // Update Firebase (Cloud Persistence)
      await userRef.set({
        "totalPoints": newTotal,
        "level": tier.name,
        "streakCount": currentStreak,
        "lastRecycleDate": now,
        "email": user.email,
        "displayName": user.displayName ?? user.email?.split('@')[0] ?? "Guest User",
      }, SetOptions(merge: true));

      // Update SQLite (Local Persistence - Quantify Self)
      await _dbHelper.updatePoints(
        newTotal, 
        currentStreak, 
        tier.name, 
        now.toDate().toIso8601String()
      );

      onComplete(pointsToAdd, newTotal, pointsToNext, currentStreak, isDoubled);
    } catch (e) {
      onError(e.toString());
    }
  }

  bool _isConsecutiveDay(Timestamp last, Timestamp current) {
    final d1 = last.toDate();
    final d2 = current.toDate();
    final diff = d2.difference(DateTime(d1.year, d1.month, d1.day)).inDays;
    return diff == 1;
  }

  bool _isSameDay(Timestamp last, Timestamp current) {
    final d1 = last.toDate();
    final d2 = current.toDate();
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }
}
