import 'package:flutter/material.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Mock states for the interactive UI
  bool _notificationsEnabled = true;
  String _selectedLanguage = "English";
  String _selectedRegion = "Delhi NCR / Uttar Pradesh";

  final List<String> _languages = ["English", "Hindi (हिंदी)", "Regional"];
  final List<String> _regions = ["Delhi NCR / Uttar Pradesh", "Mumbai Metropolitan", "Bengaluru (BMTC)"];

  @override
  Widget build(BuildContext context) {
    final themeProvider = AppThemeProvider.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile & Settings", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Digital Wallet / Pass Section ---
          const Text("Digital Transit Pass", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colorScheme.primary, colorScheme.tertiary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Student Concession Pass", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Icon(Icons.nfc, color: Colors.white),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text("Balance: ₹150.00", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.qr_code, size: 18, color: Colors.black),
                    label: const Text("Show Ticket QR", style: TextStyle(color: Colors.black)),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 40)
                    ),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- Safety & SOS Section ---
          const Text("Safety & Emergency", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
          Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Colors.redAccent, width: 1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.red.withValues(alpha: 0.1),
                child: const Icon(Icons.shield, color: Colors.red),
              ),
              title: const Text("Configure SOS Contacts"),
              subtitle: const Text("Share live tracking automatically"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Emergency contacts setup opened.")));
              },
            ),
          ),
          const SizedBox(height: 16),

          // --- Preferences Section ---
          const Text("Travel Preferences", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
          Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.location_city, color: Colors.blue),
                  title: const Text("Active Region"),
                  subtitle: Text(_selectedRegion),
                  trailing: const Icon(Icons.arrow_drop_down),
                  onTap: () => _showSelectionDialog("Select Region", _regions, _selectedRegion, (val) {
                    setState(() => _selectedRegion = val);
                  }),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language, color: Colors.orange),
                  title: const Text("App Language"),
                  subtitle: Text(_selectedLanguage),
                  trailing: const Icon(Icons.arrow_drop_down),
                  onTap: () => _showSelectionDialog("Select Language", _languages, _selectedLanguage, (val) {
                    setState(() => _selectedLanguage = val);
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- System Settings ---
          const Text("System Settings", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
          Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active, color: Colors.green),
                  title: const Text("Arrival Alerts"),
                  subtitle: const Text("Notify 5 mins before arrival"),
                  value: _notificationsEnabled,
                  onChanged: (val) => setState(() => _notificationsEnabled = val),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: Icon(themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode, color: Colors.purple),
                  title: const Text("Night / Dark Mode"),
                  subtitle: const Text("Switch application lighting"),
                  value: themeProvider.isDarkMode,
                  onChanged: (val) => themeProvider.toggleTheme(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- UPDATED: Uses groupValue instead of value inside RadioGroup ---
  void _showSelectionDialog(String title, List<String> options, String currentValue, Function(String) onSelected) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: RadioGroup<String>(
          groupValue: currentValue, // Fix applied here
          onChanged: (value) {
            if (value != null) {
              onSelected(value);
              Navigator.pop(context);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: options.map((option) => RadioListTile<String>(
              title: Text(option),
              value: option,
              // RadioListTile only needs the 'value' now, RadioGroup handles the rest
            )).toList(),
          ),
        ),
      ),
    );
  }
}