class WorkReport {
  final String id;
  final String title; // Ex: "Navire CMA CGM - Conteneur X"
  final DateTime date;
  final List<Map<String, dynamic>> countersData;
  final int totalFinal;

  WorkReport({
    required this.id,
    required this.title,
    required this.date,
    required this.countersData,
    required this.totalFinal,
  });

  // Pour la sauvegarde JSON
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'countersData': countersData,
      'totalFinal': totalFinal,
    };
  }
}