import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../services/purchase_service.dart';
import '../constants.dart';
import 'paywall_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _keyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final storage = Provider.of<StorageService>(context, listen: false);
    _keyController.text = storage.apiKey == defaultGeminiApiKey ? '' : storage.apiKey;
  }

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final purchase = Provider.of<PurchaseService>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white10,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Gemini API Key', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber)),
                  const SizedBox(height: 8),
                  const Text('Enter your own Google Gemini API key to power the AI features.', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _keyController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'API Key',
                      hintText: 'AIzaSy...',
                    ),
                    obscureText: true,
                    onChanged: (val) {
                      storage.setApiKey(val.isEmpty ? defaultGeminiApiKey : val);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white10,
            child: ListTile(
              leading: const Icon(Icons.star, color: Colors.amber),
              title: const Text('Subscription Status'),
              subtitle: Text(purchase.isPremium ? 'Premium Active' : 'Free Tier'),
              trailing: purchase.isPremium 
                ? const Icon(Icons.check_circle, color: Colors.green)
                : FilledButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaywallScreen())),
                    child: const Text('Upgrade'),
                  ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white10,
            child: ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Restore Purchases'),
              onTap: () {
                purchase.restorePurchases();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Purchase restore requested.')));
              },
            ),
          ),
        ],
      ),
    );
  }
}