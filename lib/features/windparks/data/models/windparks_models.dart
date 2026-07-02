class WindparkSummary {
  const WindparkSummary({
    required this.id,
    required this.name,
    required this.region,
    required this.turbineCount,
    required this.saved,
  });

  final String id;
  final String name;
  final String region;
  final int turbineCount;
  final bool saved;

  String get subtitle =>
      '$region · $turbineCount ${turbineCount == 1 ? 'Anlage' : 'Anlagen'}';

  WindparkSummary copyWith({
    String? id,
    String? name,
    String? region,
    int? turbineCount,
    bool? saved,
  }) {
    return WindparkSummary(
      id: id ?? this.id,
      name: name ?? this.name,
      region: region ?? this.region,
      turbineCount: turbineCount ?? this.turbineCount,
      saved: saved ?? this.saved,
    );
  }

  factory WindparkSummary.fromParkDetail(
    ParkDetail detail, {
    required bool saved,
  }) => WindparkSummary(
    id: detail.id,
    name: detail.name,
    region: detail.location,
    turbineCount: detail.turbineCount,
    saved: saved,
  );

  factory WindparkSummary.fromDashboard({
    required String id,
    required String name,
    required String subtitle,
    required bool saved,
    int? turbineCount,
  }) {
    final parts = subtitle.split(' · ');
    final region = parts.isEmpty ? subtitle : parts.first;
    final parsedTurbines = turbineCount ?? _parseTurbineCount(subtitle);
    return WindparkSummary(
      id: id,
      name: name,
      region: region,
      turbineCount: parsedTurbines,
      saved: saved,
    );
  }

  factory WindparkSummary.fromJson(Map<String, dynamic> json) =>
      WindparkSummary(
        id: json['id'] as String,
        name: json['name'] as String,
        region: json['region'] as String,
        turbineCount: (json['turbineCount'] as num).toInt(),
        saved: json['saved'] as bool,
      );
}

class WindparksHubData {
  const WindparksHubData({required this.savedCount, required this.recent});

  final int savedCount;
  final List<WindparkSummary> recent;

  factory WindparksHubData.fromJson(Map<String, dynamic> json) =>
      WindparksHubData(
        savedCount: (json['savedCount'] as num).toInt(),
        recent: (json['recent'] as List<dynamic>)
            .map((e) => WindparkSummary.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class NearbyPark {
  const NearbyPark({
    required this.id,
    required this.name,
    required this.location,
    required this.distanceKm,
  });

  final String id;
  final String name;
  final String location;
  final int distanceKm;

  factory NearbyPark.fromJson(Map<String, dynamic> json) => NearbyPark(
    id: json['id'] as String,
    name: json['name'] as String,
    location: json['location'] as String,
    distanceKm: (json['distanceKm'] as num).toInt(),
  );
}

class ParkDetail {
  const ParkDetail({
    required this.id,
    required this.name,
    required this.location,
    required this.distanceKm,
    required this.status,
    required this.turbineCount,
    required this.capacityMw,
    required this.householdsLabel,
    required this.todayProduction,
    required this.currentIndex,
    required this.productionMaxMw,
    required this.funFact,
    required this.photoLabel,
  });

  final String id;
  final String name;
  final String location;
  final int distanceKm;
  final String status;
  final int turbineCount;
  final int capacityMw;
  final String householdsLabel;
  final List<double> todayProduction;
  final int currentIndex;
  final double productionMaxMw;
  final String funFact;
  final String photoLabel;

  factory ParkDetail.fromJson(Map<String, dynamic> json) => ParkDetail(
    id: json['id'] as String,
    name: json['name'] as String,
    location: json['location'] as String,
    distanceKm: (json['distanceKm'] as num).toInt(),
    status: json['status'] as String,
    turbineCount: (json['turbineCount'] as num).toInt(),
    capacityMw: (json['capacityMw'] as num).toInt(),
    householdsLabel: json['householdsLabel'] as String,
    todayProduction: (json['todayProduction'] as List<dynamic>)
        .map((e) => (e as num).toDouble())
        .toList(),
    currentIndex: (json['currentIndex'] as num).toInt(),
    productionMaxMw: (json['productionMaxMw'] as num).toDouble(),
    funFact: json['funFact'] as String,
    photoLabel: json['photoLabel'] as String,
  );
}

class ParkLive {
  const ParkLive({
    required this.parkName,
    required this.parkSubtitle,
    required this.available,
    required this.statusTotal,
    required this.statusOperating,
    required this.statusPlanned,
    required this.statusTempOff,
    required this.statusPermOff,
    this.modelLabel,
    this.footnote,
    this.currentMw,
    this.capacityPercent,
    this.windSpeed,
    this.peopleSupplied,
    this.washingMachines,
    this.today,
    this.currentIndex,
    this.todayMaxMw,
    this.unavailableTitle,
    this.unavailableBody,
  });

  final String parkName;
  final String parkSubtitle;
  final bool available;
  final int statusTotal;
  final int statusOperating;
  final int statusPlanned;
  final int statusTempOff;
  final int statusPermOff;
  final String? modelLabel;
  final String? footnote;
  final double? currentMw;
  final int? capacityPercent;
  final double? windSpeed;
  final String? peopleSupplied;
  final String? washingMachines;
  final List<double>? today;
  final int? currentIndex;
  final double? todayMaxMw;
  final String? unavailableTitle;
  final String? unavailableBody;

  factory ParkLive.fromJson(Map<String, dynamic> json) => ParkLive(
    parkName: json['parkName'] as String,
    parkSubtitle: json['parkSubtitle'] as String,
    available: json['available'] as bool,
    statusTotal: (json['statusTotal'] as num).toInt(),
    statusOperating: (json['statusOperating'] as num).toInt(),
    statusPlanned: (json['statusPlanned'] as num).toInt(),
    statusTempOff: (json['statusTempOff'] as num).toInt(),
    statusPermOff: (json['statusPermOff'] as num).toInt(),
    modelLabel: json['modelLabel'] as String?,
    footnote: json['footnote'] as String?,
    currentMw: (json['currentMw'] as num?)?.toDouble(),
    capacityPercent: (json['capacityPercent'] as num?)?.toInt(),
    windSpeed: (json['windSpeed'] as num?)?.toDouble(),
    peopleSupplied: json['peopleSupplied'] as String?,
    washingMachines: json['washingMachines'] as String?,
    today: (json['today'] as List<dynamic>?)
        ?.map((e) => (e as num).toDouble())
        .toList(),
    currentIndex: (json['currentIndex'] as num?)?.toInt(),
    todayMaxMw: (json['todayMaxMw'] as num?)?.toDouble(),
    unavailableTitle: json['unavailableTitle'] as String?,
    unavailableBody: json['unavailableBody'] as String?,
  );
}

class FinanceItem {
  const FinanceItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String icon;
  final String title;
  final String subtitle;

  factory FinanceItem.fromJson(Map<String, dynamic> json) => FinanceItem(
    icon: json['icon'] as String,
    title: json['title'] as String,
    subtitle: json['subtitle'] as String,
  );
}

class ParkImpact {
  const ParkImpact({
    required this.parkName,
    required this.parkSubtitle,
    required this.available,
    required this.warningTitle,
    required this.warningBody,
    this.communityLabel,
    this.communityAmount,
    this.communityNote,
    this.financeHeading,
    this.financeItems = const [],
    this.funFact,
  });

  final String parkName;
  final String parkSubtitle;
  final bool available;
  final String warningTitle;
  final String warningBody;
  final String? communityLabel;
  final String? communityAmount;
  final String? communityNote;
  final String? financeHeading;
  final List<FinanceItem> financeItems;
  final String? funFact;

  factory ParkImpact.fromJson(Map<String, dynamic> json) => ParkImpact(
    parkName: json['parkName'] as String,
    parkSubtitle: json['parkSubtitle'] as String,
    available: json['available'] as bool,
    warningTitle: json['warningTitle'] as String,
    warningBody: json['warningBody'] as String,
    communityLabel: json['communityLabel'] as String?,
    communityAmount: json['communityAmount'] as String?,
    communityNote: json['communityNote'] as String?,
    financeHeading: json['financeHeading'] as String?,
    financeItems:
        (json['financeItems'] as List<dynamic>?)
            ?.map((e) => FinanceItem.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
    funFact: json['funFact'] as String?,
  );
}

class ScaleBuilding {
  const ScaleBuilding({
    required this.name,
    required this.heightLabel,
    required this.heightMeters,
    required this.kind,
    required this.highlight,
  });

  final String name;
  final String heightLabel;
  final int heightMeters;
  final String kind;
  final bool highlight;

  factory ScaleBuilding.fromJson(Map<String, dynamic> json) => ScaleBuilding(
    name: json['name'] as String,
    heightLabel: json['heightLabel'] as String,
    heightMeters: (json['heightMeters'] as num).toInt(),
    kind: json['kind'] as String,
    highlight: json['highlight'] as bool,
  );
}

class DistanceView {
  const DistanceView({
    required this.label,
    required this.note,
    required this.scale,
  });

  final String label;
  final String note;
  final double scale;

  factory DistanceView.fromJson(Map<String, dynamic> json) => DistanceView(
    label: json['label'] as String,
    note: json['note'] as String,
    scale: (json['scale'] as num).toDouble(),
  );
}

class ParkSize {
  const ParkSize({
    required this.parkName,
    required this.parkSubtitle,
    required this.available,
    required this.distances,
    this.turbineSpec,
    this.buildings = const [],
    this.unavailableTitle,
    this.unavailableBody,
  });

  final String parkName;
  final String parkSubtitle;
  final bool available;
  final List<DistanceView> distances;
  final String? turbineSpec;
  final List<ScaleBuilding> buildings;
  final String? unavailableTitle;
  final String? unavailableBody;

  factory ParkSize.fromJson(Map<String, dynamic> json) => ParkSize(
    parkName: json['parkName'] as String,
    parkSubtitle: json['parkSubtitle'] as String,
    available: json['available'] as bool,
    turbineSpec: json['turbineSpec'] as String?,
    buildings:
        (json['buildings'] as List<dynamic>?)
            ?.map((e) => ScaleBuilding.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
    distances: (json['distances'] as List<dynamic>)
        .map((e) => DistanceView.fromJson(e as Map<String, dynamic>))
        .toList(),
    unavailableTitle: json['unavailableTitle'] as String?,
    unavailableBody: json['unavailableBody'] as String?,
  );
}

class TurbineSpec {
  const TurbineSpec({required this.label, required this.value});

  final String label;
  final String value;

  factory TurbineSpec.fromJson(Map<String, dynamic> json) => TurbineSpec(
    label: json['label'] as String,
    value: json['value'] as String,
  );
}

class TurbineType {
  const TurbineType({
    required this.id,
    required this.name,
    required this.count,
    required this.manufacturer,
    required this.specs,
    required this.incomplete,
  });

  final String id;
  final String name;
  final int count;
  final String? manufacturer;
  final List<TurbineSpec> specs;
  final bool incomplete;

  factory TurbineType.fromJson(Map<String, dynamic> json) => TurbineType(
    id: json['id'] as String,
    name: json['name'] as String,
    count: (json['count'] as num).toInt(),
    manufacturer: json['manufacturer'] as String?,
    specs: (json['specs'] as List<dynamic>)
        .map((e) => TurbineSpec.fromJson(e as Map<String, dynamic>))
        .toList(),
    incomplete: json['incomplete'] as bool,
  );
}

class ParkTech {
  const ParkTech({
    required this.parkName,
    required this.parkSubtitle,
    required this.typeCount,
    required this.turbineCount,
    required this.types,
  });

  final String parkName;
  final String parkSubtitle;
  final int typeCount;
  final int turbineCount;
  final List<TurbineType> types;

  factory ParkTech.fromJson(Map<String, dynamic> json) => ParkTech(
    parkName: json['parkName'] as String,
    parkSubtitle: json['parkSubtitle'] as String,
    typeCount: (json['typeCount'] as num).toInt(),
    turbineCount: (json['turbineCount'] as num).toInt(),
    types: (json['types'] as List<dynamic>)
        .map((e) => TurbineType.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class SearchSuggestion {
  const SearchSuggestion({
    required this.id,
    required this.name,
    required this.region,
    required this.type,
  });

  final String id;
  final String name;
  final String region;
  final String type;

  bool get isPark => type == 'park';

  factory SearchSuggestion.fromJson(Map<String, dynamic> json) =>
      SearchSuggestion(
        id: json['id'] as String,
        name: json['name'] as String,
        region: json['region'] as String,
        type: json['type'] as String,
      );
}

class SavedPark {
  const SavedPark({
    required this.id,
    required this.name,
    required this.region,
    required this.distanceKm,
    required this.turbineCount,
  });

  final String id;
  final String name;
  final String region;
  final int distanceKm;
  final int turbineCount;

  WindparkSummary toSummary({required bool saved}) => WindparkSummary(
    id: id,
    name: name,
    region: region,
    turbineCount: turbineCount,
    saved: saved,
  );

  factory SavedPark.fromParkDetail(ParkDetail detail) => SavedPark(
    id: detail.id,
    name: detail.name,
    region: detail.location,
    distanceKm: detail.distanceKm,
    turbineCount: detail.turbineCount,
  );

  factory SavedPark.fromJson(Map<String, dynamic> json) => SavedPark(
    id: json['id'] as String,
    name: json['name'] as String,
    region: json['region'] as String,
    distanceKm: (json['distanceKm'] as num).toInt(),
    turbineCount: (json['turbineCount'] as num).toInt(),
  );
}

int _parseTurbineCount(String subtitle) {
  final match = RegExp(r'·\s*(\d+)\s+Anlagen?').firstMatch(subtitle);
  return int.tryParse(match?.group(1) ?? '') ?? 0;
}
