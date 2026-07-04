import 'package:flutter/material.dart';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../utils/mock_data.dart';
import '../models/transport_model.dart';

class BusScreen extends StatefulWidget {
  const BusScreen({super.key});

  @override
  State<BusScreen> createState() => _BusScreenState();
}

class _BusScreenState extends State<BusScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _startController = TextEditingController();
  final TextEditingController _destController = TextEditingController();

  bool _isScanning = false;
  List<Map<String, dynamic>> _nearbyBuses = [];
  bool _hasScanned = false;

  double? _userLat;
  double? _userLng;

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location services are disabled. Please enable them.')));
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permissions are denied.')));
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permissions are permanently denied.')));
      return false;
    }
    return true;
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295;
    var a = 0.5 - cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  void _scanArea() async {
    setState(() {
      _isScanning = true;
      _hasScanned = false;
    });

    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) {
      setState(() => _isScanning = false);
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high)
      );

      _userLat = position.latitude;
      _userLng = position.longitude;

      List<Map<String, dynamic>> foundBuses = [];

      for (var bus in MockTransitData.data.where((v) => v.type == "Bus")) {
        double distance = _calculateDistance(_userLat!, _userLng!, bus.lat, bus.lng);
        if (distance <= 100.0) {
          foundBuses.add({
            'bus': bus,
            'distance': distance,
          });
        }
      }

      foundBuses.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));

      setState(() {
        _nearbyBuses = foundBuses;
        _isScanning = false;
        _hasScanned = true;
      });
    } catch (e) {
      setState(() => _isScanning = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to get current location.')));
    }
  }

  void _searchVehicle(String id) {
    if (id.isEmpty) return;
    final normalizedId = id.trim().toUpperCase();
    if (!MockTransitData.searchHistory.contains(normalizedId)) {
      MockTransitData.searchHistory.insert(0, normalizedId);
    }
    try {
      TransportModel matched = MockTransitData.data.firstWhere(
              (element) => element.specialId.toUpperCase() == normalizedId && element.type == 'Bus'
      );
      _showMapBottomSheet(matched);
    } catch (e) {
      _showErrorDialog(normalizedId);
    }
  }

  void _findRoute() {
    FocusScope.of(context).unfocus();
    String start = _startController.text.trim().toLowerCase();
    String dest = _destController.text.trim().toLowerCase();
    if (start.isEmpty || dest.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter both locations.")));
      return;
    }
    List<TransportModel> possibleRoutes = MockTransitData.data.where((vehicle) {
      return vehicle.type == 'Bus' &&
          (vehicle.locationString.toLowerCase().contains(dest) || vehicle.locationString.toLowerCase().contains(start));
    }).toList();
    _showRoutesBottomSheet(possibleRoutes);
  }

  void _showMapBottomSheet(TransportModel vehicle) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10)
                      )
                  )
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.directions_bus, color: Colors.green, size: 28),
                  const SizedBox(width: 10),
                  Text("${vehicle.specialId} • ${vehicle.vehicleNumber}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              Text(vehicle.locationString, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),

              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(vehicle.lat, vehicle.lng),
                      initialZoom: 15.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.live_location',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(vehicle.lat, vehicle.lng),
                            width: 50,
                            height: 50,
                            alignment: Alignment.topCenter,
                            child: const CustomTransitMarker(icon: Icons.directions_bus, color: Colors.green),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text("Close Map"),
              )
            ],
          ),
        );
      },
    );
  }

  void _showErrorDialog(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Bus Not Found"),
        content: Text("No live bus found with code '$id'."),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
    );
  }

  void _showRoutesBottomSheet(List<TransportModel> routes) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 20),
              Text("Available Bus Routes to ${_destController.text}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              if (routes.isEmpty)
                const Padding(padding: EdgeInsets.all(20.0), child: Center(child: Text("No direct bus routes found.")))
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: routes.length,
                    itemBuilder: (context, index) {
                      final route = routes[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green.withValues(alpha: 0.2),
                            child: const Icon(Icons.directions_bus, color: Colors.green),
                          ),
                          title: Text(route.specialId),
                          subtitle: Text("Near: ${route.locationString}"),
                          trailing: const Icon(Icons.map, color: Colors.blue),
                          onTap: () {
                            Navigator.pop(context);
                            _showMapBottomSheet(route);
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Find Bus Route", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  TextField(controller: _startController, decoration: InputDecoration(prefixIcon: const Icon(Icons.circle_outlined, color: Colors.green), hintText: "Starting Location", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 10),
                  TextField(controller: _destController, decoration: InputDecoration(prefixIcon: const Icon(Icons.location_on, color: Colors.red), hintText: "Destination", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(onPressed: _findRoute, icon: const Icon(Icons.search), label: const Text("Search Buses"), style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          const Text("Live Bus Tracker", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: _idController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: "Enter Bus ID (Ex: B-101)",
              prefixIcon: const Icon(Icons.directions_bus),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              suffixIcon: IconButton(
                icon: const Icon(Icons.radar, color: Colors.blue),
                onPressed: () => _searchVehicle(_idController.text),
              ),
            ),
          ),
          const SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Buses Near Me", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: _isScanning ? null : _scanArea,
                icon: _isScanning
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.radar),
                label: Text(_isScanning ? "Scanning..." : "Scan Area"),
              )
            ],
          ),
          const SizedBox(height: 10),

          if (!_hasScanned && !_isScanning)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(30.0),
                child: Column(
                  children: [
                    Icon(Icons.location_searching, size: 50, color: Colors.grey.withValues(alpha: 0.5)),
                    const SizedBox(height: 10),
                    const Text("Tap 'Scan Area' to find buses near you", style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            )
          else if (_hasScanned && _nearbyBuses.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(20.0), child: Text("No buses found within 100km.")))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _nearbyBuses.length,
              itemBuilder: (context, index) {
                final TransportModel bus = _nearbyBuses[index]['bus'];
                final double distance = _nearbyBuses[index]['distance'];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                        backgroundColor: Colors.green.withValues(alpha: 0.2),
                        child: const Icon(Icons.directions_bus, color: Colors.green)
                    ),
                    title: Text("${bus.specialId} • ${bus.vehicleNumber}", style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(bus.locationString),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Icon(Icons.near_me, size: 16, color: Colors.blue),
                        Text("${distance.toStringAsFixed(1)} km", style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                    onTap: () => _showMapBottomSheet(bus),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// --- Custom Styled Map Marker ---
class CustomTransitMarker extends StatelessWidget {
  final IconData icon;
  final Color color;

  const CustomTransitMarker({super.key, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        Positioned(
          bottom: 0,
          child: CustomPaint(
            size: const Size(12, 10),
            painter: TrianglePainter(color: color),
          ),
        ),
      ],
    );
  }
}

class TrianglePainter extends CustomPainter {
  final Color color;
  TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}