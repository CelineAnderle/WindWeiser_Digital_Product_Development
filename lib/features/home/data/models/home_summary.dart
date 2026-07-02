/// Datenmodell für den Home-Screen.
///
/// Entspricht der JSON-Antwort von `GET /home/summary`. Die Form ist bewusst
/// so gewählt, wie sie auch das echte Backend später liefern soll – der
/// aktuelle Mock-Server bedient genau diesen Vertrag.
class HomeSummary {
  const HomeSummary({
    required this.greeting,
    required this.userName,
    required this.generationGwh,
    required this.shareOfDemandPercent,
    required this.windparksDiscovered,
    required this.newFunfacts,
    required this.badgesEarned,
    required this.badgesTotal,
    required this.funfactOfDay,
  });

  final String greeting;
  final String userName;
  // null = SMARD hat für heute noch keine Stunde veröffentlicht (frühmorgens).
  final double? generationGwh;
  final int? shareOfDemandPercent;
  final int windparksDiscovered;
  final int newFunfacts;
  final int badgesEarned;
  final int badgesTotal;
  final String funfactOfDay;

  factory HomeSummary.fromJson(Map<String, dynamic> json) {
    return HomeSummary(
      greeting: json['greeting'] as String,
      userName: json['userName'] as String,
      generationGwh: (json['generationGwh'] as num?)?.toDouble(),
      shareOfDemandPercent: (json['shareOfDemandPercent'] as num?)?.toInt(),
      windparksDiscovered: (json['windparksDiscovered'] as num).toInt(),
      newFunfacts: (json['newFunfacts'] as num).toInt(),
      badgesEarned: (json['badgesEarned'] as num).toInt(),
      badgesTotal: (json['badgesTotal'] as num).toInt(),
      funfactOfDay: json['funfactOfDay'] as String,
    );
  }
}
