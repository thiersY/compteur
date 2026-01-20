import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/counter.dart';

class StorageService {
  static const String _storageKey = 'tally_master_counters';

  // Sauvegarder la liste complète
  Future<void> saveCounters(List<Counter> counters) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      counters.map((c) => c.toMap()).toList(),
    );
    await prefs.setString(_storageKey, encodedData);
  }

  // Charger la liste
  Future<List<Counter>> loadCounters() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_storageKey);
    
    if (data == null) return [];

    final List<dynamic> decodedData = jsonDecode(data);
    return decodedData.map((item) => Counter.fromMap(item)).toList();
  }
}