import 'package:flutter/material.dart';
import 'bus_screen.dart';
import 'train_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0; // Default to Buses now

  final List<Widget> _screens = [
    const BusScreen(),
    const TrainScreen(),
    const HistoryScreen(),
  ];

  final List<String> _titles = [
    "Bus Transit Directory",
    "Rail & Train Networks",
    "Search Logs & History"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex], style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 2,
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.commute, size: 48, color: Theme.of(context).colorScheme.onPrimaryContainer),
                    const SizedBox(height: 10),
                    Text(
                      "Transit Control Panel",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.directions_bus),
              title: const Text("Buses Network"),
              onTap: () { Navigator.pop(context); setState(() => _selectedIndex = 0); },
            ),
            ListTile(
              leading: const Icon(Icons.train),
              title: const Text("Trains Network"),
              onTap: () { Navigator.pop(context); setState(() => _selectedIndex = 1); },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("App Settings"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              },
            ),
          ],
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.directions_bus_outlined), selectedIcon: Icon(Icons.directions_bus), label: 'Buses'),
          NavigationDestination(icon: Icon(Icons.train_outlined), selectedIcon: Icon(Icons.train), label: 'Trains'),
          NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}