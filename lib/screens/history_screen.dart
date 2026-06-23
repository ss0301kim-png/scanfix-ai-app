import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import 'analysis_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final history = storage.getHistory();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Repair History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await storage.clearHistory();
              // hacky way to force rebuild in stateless widget using provider
              // ignore: use_build_context_synchronously
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
            },
          )
        ],
      ),
      body: history.isEmpty
          ? const Center(child: Text('No saved repairs yet.', style: TextStyle(color: Colors.white70)))
          : ListView.builder(
              itemCount: history.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final item = history[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AnalysisScreen(initialResult: item),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: item.imagePath.isNotEmpty && File(item.imagePath).existsSync()
                              ? Image.file(File(item.imagePath), fit: BoxFit.cover)
                              : const Icon(Icons.image_not_supported, size: 40),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.diagnosis,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.monetization_on, size: 14, color: Colors.amber),
                                    const SizedBox(width: 4),
                                    Text(item.estimatedCost, style: const TextStyle(color: Colors.white70)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}