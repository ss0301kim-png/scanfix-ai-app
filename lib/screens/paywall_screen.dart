import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/purchase_service.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final purchase = Provider.of<PurchaseService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upgrade to Premium'),
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.amber.shade900.withOpacity(0.4)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),
                const Icon(Icons.star, size: 80, color: Colors.amber),
                const SizedBox(height: 24),
                const Text(
                  'ScanFix Premium',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Unlock unlimited AI repair guides and save money by fixing things yourself.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 48),
                _buildFeatureRow(Icons.all_inclusive, 'Unlimited AI Scans'),
                _buildFeatureRow(Icons.handyman, 'Detailed Step-by-Step Guides'),
                _buildFeatureRow(Icons.support_agent, 'Priority Analysis Speed'),
                const Spacer(),
                if (purchase.isLoading)
                  const CircularProgressIndicator(color: Colors.amber)
                else if (purchase.isPremium)
                  const Text('You are already a Premium member!', style: TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold))
                else if (purchase.products.isNotEmpty)
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                      onPressed: () => purchase.buyPremium(purchase.products.first),
                      child: Text('Subscribe \${purchase.products.first.price} / month', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  )
                else
                  const Text('Subscriptions currently unavailable.', style: TextStyle(color: Colors.redAccent)),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => purchase.restorePurchases(),
                  child: const Text('Restore Purchases', style: TextStyle(color: Colors.white70)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber),
          const SizedBox(width: 16),
          Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}