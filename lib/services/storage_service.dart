import 'package:shared_preferences/shared_preferences.dart';
import '../models/repair_result.dart';
import '../constants.dart';

class StorageService {
  static const String _scansKey = 'free_scans_count';
  static const String _historyKey = 'repair_history';
  static const String _apiKeyKey = 'gemini_api_key';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  int get freeScansCount {
    return _prefs?.getInt(_scansKey) ?? 0;
  }

  Future<void> incrementScans() async {
    int current = freeScansCount;
    await _prefs?.setInt(_scansKey, current + 1);
  }

  String get apiKey {
    return _prefs?.getString(_apiKeyKey) ?? defaultGeminiApiKey;
  }

  Future<void> setApiKey(String key) async {
    await _prefs?.setString(_apiKeyKey, key);
  }

  List<RepairResult> getHistory() {
    final List<String>? historyStr = _prefs?.getStringList(_historyKey);
    if (historyStr == null) return [];
    
    return historyStr.map((str) => RepairResult.fromJson(str)).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> saveRepairResult(RepairResult result) async {
    final history = getHistory();
    history.add(result);
    final historyStr = history.map((r) => r.toJson()).toList();
    await _prefs?.setStringList(_historyKey, historyStr);
  }
  
  Future<void> clearHistory() async {
    await _prefs?.remove(_historyKey);
  }
}