import 'package:material_ui/material_ui.dart';

/// Secondary configuration. Sections land with their features (default
/// sorting, notifications, haptics, privacy, licenses).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('About Tictac'),
            subtitle: Text('Version 1.0.0 · Fully offline, account-free'),
          ),
        ],
      ),
    );
  }
}
