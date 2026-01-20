import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/counter.dart';
import '../services/storage_service.dart';

class CounterProvider with ChangeNotifier {
  final StorageService _storage = StorageService();
  final Uuid _uuid = const Uuid();

  List<Counter> _counters = [];
  String _selectedTag = ""; // La balise actuellement affichée

  List<Counter> get counters => _counters;
  String get selectedTag => _selectedTag;

  // Filtrer les compteurs par la balise sélectionnée
  List<Counter> get filteredCounters {
    return _counters.where((c) => c.tag == _selectedTag).toList();
  }

  // Liste de toutes les balises créées (pour le Drawer)
  List<String> get allTags {
    return _counters.map((c) => c.tag).toSet().toList();
  }

  CounterProvider() { _init(); }

  Future<void> _init() async {
    _counters = await _storage.loadCounters();
    if (allTags.isNotEmpty) _selectedTag = allTags.last;
    notifyListeners();
  }

  // ÉTAPE 1 : Créer une nouvelle balise (vide au début)
  void addNewTag(String tagName) {
    _selectedTag = tagName;
    // On crée un compteur factice "Initial" ou on laisse vide
    notifyListeners();
  }

  void setTag(String tag) {
    _selectedTag = tag;
    notifyListeners();
  }

  // ÉTAPE 2 : Ajouter des compteurs dans la balise active
  void addCounterToActiveTag(String name, {int inc = 1, int dec = 1}) {
    _counters.add(Counter(
      id: _uuid.v4(),
      name: name,
      tag: _selectedTag,
      colorValue: Colors.orange.value,
      incrementStep: inc,
      decrementStep: dec,
    ));
    _saveAndNotify();
  }

  // ÉTAPE 3 : Clôturer (Verrouiller) la balise
  void finalizeCurrentTag() {
    for (var c in _counters) {
      if (c.tag == _selectedTag) c.isLocked = true;
    }
    _saveAndNotify();
  }

  // --- Actions ---
  void increment(int index) {
    final c = filteredCounters[index];
    if (!c.isLocked) {
      c.value += c.incrementStep;
      _saveAndNotify();
    }
  }

  void decrement(int index) {
    final c = filteredCounters[index];
    if (!c.isLocked && c.value >= c.decrementStep) {
      c.value -= c.decrementStep;
      _saveAndNotify();
    }
  }

  void deleteTag(String tag) {
    _counters.removeWhere((c) => c.tag == tag);
    if (_selectedTag == tag) _selectedTag = allTags.isNotEmpty ? allTags.first : "";
    _saveAndNotify();
  }

  void _saveAndNotify() {
    _storage.saveCounters(_counters);
    notifyListeners();
  }

  void toggleSelection(int index) {
  filteredCounters[index].isSelected = !filteredCounters[index].isSelected;
  _saveAndNotify();
  }
  int get totalSum {
  return filteredCounters
      .where((c) => c.isSelected)
      .fold(0, (sum, item) => sum + item.value);
  }
}