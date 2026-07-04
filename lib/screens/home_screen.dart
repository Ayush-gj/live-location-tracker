import 'package:flutter/material.dart';
import '../utils/mock_data.dart';
import '../models/transport_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _idController = TextEditingController();

  // Controllers for the Routing Section
  final TextEditingController _startController = TextEditingController();
  final TextEditingController _destController = TextEditingController();

  // --- Quick Live Tracking Logic ---
  void _searchVehicle(String id) {
    if (id.isEmpty) return;

    final normalizedId = id.trim().toUpperCase();

    if (!MockTransitData.searchHistory.contains(normalizedId)) {
      MockTransitData.searchHistory.insert(0, normalizedId);
    }

    try {
      TransportModel matched = MockTransitData.data.firstWhere(
              (element) => element.specialId.toUpperCase() == normalizedId
      );
      _showResultDialog(matched);
    } catch (e) {
      _showErrorDialog(normalizedId);
    }
  }

  void _showResultDialog(TransportModel vehicle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(vehicle.type == 'Bus' ? Icons.directions_bus : Icons.train, color: Colors.blue),
            const SizedBox(width: 10),
            Text(vehicle.specialId),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Reg/Loco No: ${vehicle.vehicleNumber}", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text("Live Status Placement:", style: TextStyle(color: Colors.grey, fontSize: 13)),
            Text(vehicle.locationString, style: const TextStyle(fontSize: 16)),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Dismiss"),
          )
        ],
      ),
    );
  }

  void _showErrorDialog(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("ID Not Found"),
        content: Text("No live transport active with code '$id'. Verify code format (Ex: B-104 or T-102)."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK")),
        ],
      ),
    );
  }

  // --- Find Your Route Logic (Prototype) ---
  void _findRoute() {
    FocusScope.of(context).unfocus(); // Close the keyboard

    String start = _startController.text.trim().toLowerCase();
    String dest = _destController.text.trim().toLowerCase();

    if (start.isEmpty || dest.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter both starting and destination locations.")),
      );
      return;
    }

    // Mock Logic: Find any transport where the location string contains the destination keyword
    // In a real app, this would use a Graph Routing algorithm.
    List<TransportModel> possibleRoutes = MockTransitData.data.where((vehicle) {
      return vehicle.locationString.toLowerCase().contains(dest) ||
          vehicle.locationString.toLowerCase().contains(start);
    }).toList();

    _showRoutesBottomSheet(possibleRoutes);
  }

  void _showRoutesBottomSheet(List<TransportModel> routes) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text("Available Routes to ${_destController.text}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              if (routes.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(child: Text("No direct routes found for this query.")),
                )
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
                            backgroundColor: (route.type == 'Bus' ? Colors.green : Colors.orange).withValues(alpha: 0.2),
                            child: Icon(route.type == 'Bus' ? Icons.directions_bus : Icons.train,
                                color: route.type == 'Bus' ? Colors.green : Colors.orange),
                          ),
                          title: Text("${route.specialId} - ${route.type}"),
                          subtitle: Text("Currently near: ${route.locationString}"),
                          trailing: const Icon(Icons.map, color: Colors.blue),
                          onTap: () {
                            Navigator.pop(context); // Close bottom sheet
                            _showResultDialog(route); // Show the details dialog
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
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Search Section ---
            const Text("Find Your Route", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _startController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.circle_outlined, color: Colors.green),
                        hintText: "Enter Starting Location (e.g. Noida)",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _destController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.location_on, color: Colors.red),
                        hintText: "Enter Destination (e.g. New Delhi)",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: _findRoute, // Attached the new function here!
                      icon: const Icon(Icons.search),
                      label: const Text("Find Route Options"),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // --- Quick Live Status Section ---
            const Text("Quick Live Beacon Status", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Card(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _idController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: "Enter Special ID (Ex: B-101, T-104)",
                        prefixIcon: const Icon(Icons.qr_code),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        fillColor: Theme.of(context).colorScheme.surface,
                        filled: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => _searchVehicle(_idController.text),
                      icon: const Icon(Icons.radar),
                      label: const Text("Track Live Fleet"),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}