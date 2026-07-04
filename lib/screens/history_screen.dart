import 'package:flutter/material.dart';
import '../utils/mock_data.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = MockTransitData.searchHistory;

    if (history.isEmpty) {
      return const Center(
        child: Text("No tracking queries logged yet.", style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: history.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blueGrey.withValues(alpha: 0.2),
              child: const Icon(Icons.history, color: Colors.blueGrey),
            ),
            title: Text("Queried ID: ${history[index]}", style: const TextStyle(fontWeight: FontWeight.w500)),
            trailing: const Icon(Icons.arrow_forward, size: 16),
          ),
        );
      },
    );
  }
}