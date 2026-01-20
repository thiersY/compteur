import 'package:flutter/material.dart';

class Counter {
  final String id;
  String name;
  int value;
  int incrementStep;
  int decrementStep;
  String tag;
  int colorValue;
  bool isLocked;
  bool isSelected; // Ajouté pour la gestion de la somme

  Counter({
    required this.id,
    required this.name,
    this.value = 0,
    this.incrementStep = 1,
    this.decrementStep = 1,
    required this.tag,
    required this.colorValue,
    this.isLocked = false,
    this.isSelected = true, // Sélectionné par défaut
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id, 'name': name, 'value': value,
      'incrementStep': incrementStep, 'decrementStep': decrementStep,
      'tag': tag, 'colorValue': colorValue, 
      'isLocked': isLocked, 'isSelected': isSelected,
    };
  }

  factory Counter.fromMap(Map<String, dynamic> map) {
    return Counter(
      id: map['id'], name: map['name'], value: map['value'],
      incrementStep: map['incrementStep'] ?? 1,
      decrementStep: map['decrementStep'] ?? 1,
      tag: map['tag'], colorValue: map['colorValue'],
      isLocked: map['isLocked'] ?? false,
      isSelected: map['isSelected'] ?? true,
    );
  }
}