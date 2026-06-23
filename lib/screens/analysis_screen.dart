import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/repair_result.dart';
import '../services/gemini_service.dart';
import '../services/storage_service.dart';

class AnalysisScreen extends StatefulWidget {
  final String? imagePath;
  final RepairResult? initialResult;

  const AnalysisScreen({super.key, this.imagePath, this.initialResult}) 
    : assert(imagePath != null || initialResult != null);

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  bool _isLoading = true;
  String? _error;
  RepairResult? _result;

  @override
  void initState() {
    super.initState();
    if (widget.initialResult != null) {
      _result = widget.initialResult;
      _isLoading = false;
    } else {
      _analyzeImage();
    }
  }

  Future<void> _analyzeImage() async {
    try {
      final storage = Provider.of<StorageService>(context, listen: false);
      final gemini = GeminiService(storage.apiKey);
      final result = await gemini.analyzeImage(widget.imagePath!);
      
      setState(() {
        _result = result;
        _isLoading = false;
      });

      // Auto-save to history
      await storage.saveRepairResult(result);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy': return Colors.green;
      case 'medium': return Colors.orange;
      case 'hard': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Repair Guide'),
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.amber),
                  SizedBox(height: 24),
                  Text('Analyzing damage with Gemini AI...', 
                    style: TextStyle(fontSize: 16, color: Colors.white70)),
                ],
              ),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 64),
                        const SizedBox(height: 16),
                        Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Go Back'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_result!.imagePath.isNotEmpty && File(_result!.imagePath).existsSync())
                        Image.file(
                          File(_result!.imagePath),
                          height: 250,
                          fit: BoxFit.cover,
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Card(
                              color: Colors.white10,
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Diagnosis', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.amber)),
                                    const SizedBox(height: 8),
                                    Text(_result!.diagnosis, style: const TextStyle(fontSize: 16)),
                                    const Divider(height: 32),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text('Difficulty', style: TextStyle(color: Colors.white70)),
                                            const SizedBox(height: 4),
                                            Chip(
                                              label: Text(_result!.difficulty, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                                              backgroundColor: _getDifficultyColor(_result!.difficulty),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            const Text('Est. Cost', style: TextStyle(color: Colors.white70)),
                                            const SizedBox(height: 4),
                                            Text(_result!.estimatedCost, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text('Required Materials', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber)),
                            const SizedBox(height: 8),
                            ..._result!.materials.map((m) => ListTile(
                              leading: const Icon(Icons.handyman, color: Colors.white70),
                              title: Text(m),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            )),
                            const SizedBox(height: 16),
                            const Text('Step-by-Step Guide', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber)),
                            const SizedBox(height: 8),
                            ..._result!.steps.asMap().entries.map((e) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: Colors.amber,
                                        foregroundColor: Colors.black,
                                        child: Text('\${e.key + 1}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(e.value, style: const TextStyle(fontSize: 16, height: 1.4)),
                                      ),
                                    ],
                                  ),
                                )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}