import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'models.dart';
import 'reward_manager.dart';
import 'database_helper.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'logger.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final RewardManager _rewardManager = RewardManager();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  // UPM Campus coordinates
  final LatLng _upmCampus = const LatLng(40.4523, -3.7261);
  
  LatLng _currentLocation = const LatLng(40.4523, -3.7261);
  double _currentAccuracy = 0;
  final List<LatLng> _recordedPath = []; 
  bool _isRecording = false;
  bool _followUser = true; 
  bool _hasGpsFix = false;
  double _totalDistance = 0; 
  String? _lastBinIdTriggered;
  StreamSubscription<Position>? _positionStream;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      _startLocationUpdates();
    });
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  void _onLocationUpdate(Position position) {
    if (!mounted) return;
    final newLatLng = LatLng(position.latitude, position.longitude);
    debugPrint("📍 GPS: Update @ ${position.latitude}, ${position.longitude}");
    
    setState(() {
      _hasGpsFix = true;
      _currentAccuracy = position.accuracy;
      
      if (_isRecording && _recordedPath.isNotEmpty) {
        final lastPoint = _recordedPath.last;
        _totalDistance += Geolocator.distanceBetween(
          lastPoint.latitude, lastPoint.longitude,
          newLatLng.latitude, newLatLng.longitude
        );
      }
      
      _currentLocation = newLatLng;
      if (_isRecording) {
        _recordedPath.add(newLatLng);
        _recordLocation(position); // Move here to ensure it only records when session is active
      }
    });

    if (_followUser) {
      _mapController.move(newLatLng, _mapController.camera.zoom);
    }
    
    _checkProximity(position);
  }

  Future<void> _startLocationUpdates() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnackBar("Please enable Location Services.", Colors.orange);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnackBar("Location permission denied.", Colors.red);
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        _showSnackBar("Location access is permanently blocked.", Colors.red);
        return;
      }

      late LocationSettings locationSettings;
      if (defaultTargetPlatform == TargetPlatform.android) {
        locationSettings = AndroidSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 0,
          intervalDuration: const Duration(seconds: 3),
          foregroundNotificationConfig: const ForegroundNotificationConfig(
            notificationText: "Tracking your sustainability journey",
            notificationTitle: "EcoRoute Active",
            enableWakeLock: true,
          ),
        );
      } else {
        locationSettings = AppleSettings(
          accuracy: LocationAccuracy.best,
          activityType: ActivityType.fitness,
          distanceFilter: 0,
          showBackgroundLocationIndicator: true,
        );
      }

      _positionStream?.cancel();
      _positionStream = Geolocator.getPositionStream(locationSettings: locationSettings)
          .listen((Position position) {
        _onLocationUpdate(position);
      }, onError: (e) {
        debugPrint("❌ GPS Stream Error: $e");
        setState(() => _hasGpsFix = false);
      });

      Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        timeLimit: const Duration(seconds: 10),
      ).then((pos) {
        _onLocationUpdate(pos);
        _mapController.move(_currentLocation, 17.0);
      }).catchError((e) {
        debugPrint("⚠️ Initial fix failed, waiting for stream updates...");
      });
      
    } catch (e) {
      debugPrint("⚠️ Critical Sensor Error: $e");
    }
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: color, behavior: SnackBarBehavior.floating),
      );
    }
  }

  void _recordLocation(Position position) async {
    final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    final userId = FirebaseAuth.instance.currentUser?.uid ?? "Guest";
    
    final entity = LocationEntity(
      latitude: position.latitude,
      longitude: position.longitude,
      altitude: position.altitude,
      timestamp: timestamp,
      userId: userId,
    );
    
    await _dbHelper.insertLocation(entity);
    debugPrint("💾 Saved to SQLite: ${position.latitude}, ${position.longitude}");
  }

  void _goToUPM() {
    setState(() => _followUser = false);
    _mapController.move(_upmCampus, 17.0);
    _showSnackBar("Teleporting to UPM Madrid Campus", Colors.green);
  }

  void _toggleRecording() {
    setState(() {
      _isRecording = !_isRecording;
      if (_isRecording) {
        _recordedPath.clear();
        _totalDistance = 0;
        _recordedPath.add(_currentLocation);
      }
    });
    
    _showSnackBar(
      _isRecording ? "Tracking session started" : "Tracking session stopped",
      _isRecording ? Colors.redAccent : Colors.green
    );
  }

  void _checkProximity(Position userLocation) {
    for (var bin in CampusData.exampleBins) {
      double distance = Geolocator.distanceBetween(
        userLocation.latitude, userLocation.longitude,
        bin.latitude, bin.longitude
      );

      if (distance <= 20.0) { 
        if (_lastBinIdTriggered != bin.id) {
          _lastBinIdTriggered = bin.id;
          _showRecycleDialog(bin);
        }
        return;
      }
    }
    _lastBinIdTriggered = null;
  }

  void _showRecycleDialog(RecyclingBin bin) {
    String emoji = _getEmoji(bin.type);
    int points = _rewardManager.getPointsForBin(bin.type);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 50)),
            Text("${bin.type.name} Bin Detected!", textAlign: TextAlign.center),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(bin.address, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Text("Earn +$points points by recycling here.", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Later")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _rewardManager.updatePoints(
                binType: bin.type,
                onComplete: (earned, total, needed, streak, isDoubled) {
                  _showSnackBar("Success! +$earned pts. Total: $total", Colors.green);
                },
                onError: (error) => Logger.error("Recycle Failed", error),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            child: const Text("Recycle Now"),
          ),
        ],
      ),
    );
  }

  String _getEmoji(BinType type) {
    switch (type) {
      case BinType.PAPER: return "📄";
      case BinType.GLASS: return "🫙";
      case BinType.PLASTIC: return "🥤";
      case BinType.ORGANIC: return "🍏";
      case BinType.BATTERY: return "🔋";
      case BinType.E_WASTE: return "💻";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sustainability Map"),
        actions: [
          IconButton(
            icon: Icon(_followUser ? Icons.gps_fixed : Icons.gps_not_fixed, color: _followUser ? Colors.white : Colors.white54),
            onPressed: () => setState(() => _followUser = !_followUser),
            tooltip: "Lock camera to me",
          ),
          IconButton(
            icon: Icon(_isRecording ? Icons.stop_circle : Icons.fiber_manual_record, 
                  color: _isRecording ? Colors.red : Colors.white),
            onPressed: _toggleRecording,
            tooltip: _isRecording ? "Stop Session" : "Record Path",
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentLocation,
              initialZoom: 17.0,
              onPositionChanged: (pos, hasGesture) {
                if (hasGesture && _followUser) {
                  setState(() => _followUser = false);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.ecoroute.madrid',
              ),
              PolylineLayer(
                polylines: [
                  Polyline<Object>(
                    points: List.from(_recordedPath),
                    color: Colors.blueAccent,
                    strokeWidth: 4.0,
                  ),
                ],
              ),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _currentLocation,
                    radius: _currentAccuracy,
                    useRadiusInMeter: true,
                    color: Colors.blue.withOpacity(0.1),
                    borderColor: Colors.blue.withOpacity(0.3),
                    borderStrokeWidth: 1,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  if (_recordedPath.isNotEmpty)
                    Marker(
                      point: _recordedPath.first,
                      child: const Column(children: [Icon(Icons.flag, color: Colors.green), Text("START", style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold))]),
                    ),
                  Marker(
                    point: _currentLocation,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.my_location, color: Colors.blue, size: 35),
                  ),
                  ...CampusData.exampleBins.map((bin) => Marker(
                    point: LatLng(bin.latitude, bin.longitude),
                    width: 45,
                    height: 45,
                    child: GestureDetector(
                      onTap: () => _showRecycleDialog(bin),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4)],
                          border: Border.all(color: Colors.green, width: 2),
                        ),
                        child: Center(child: Text(_getEmoji(bin.type), style: const TextStyle(fontSize: 22))),
                      ),
                    ),
                  )),
                ],
              ),
            ],
          ),
          // Tracking Status Badge
          Positioned(
            top: 12,
            left: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 12, color: _hasGpsFix ? Colors.green : Colors.redAccent),
                      const SizedBox(width: 6),
                      Text(
                        _hasGpsFix ? "LIVE TRACKING" : "WAKING GPS...",
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // UPM Campus Button
                ElevatedButton.icon(
                  onPressed: _goToUPM,
                  icon: const Icon(Icons.school, size: 16),
                  label: const Text("GO TO UPM CAMPUS", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade900,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          if (_isRecording)
            Positioned(
              bottom: 16,
              left: 16,
              child: Card(
                color: Colors.white.withOpacity(0.95),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("DISTANCE TRAVELLED", style: TextStyle(fontSize: 10, color: Colors.grey)),
                      Text(
                        "${(_totalDistance / 1000).toStringAsFixed(2)} km",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() => _followUser = true);
          _mapController.move(_currentLocation, 17.0);
          _showSnackBar("Re-centering map on you...", Colors.blue);
        },
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
