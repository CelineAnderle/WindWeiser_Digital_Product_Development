// Datenmodelle für den Windnadeln-Tab.
// Endpoints: /nadeln/overview, /nadeln/bundeslaender, /nadeln/bundesland/{id},
// /nadeln/eigenschaften, /nadeln/momente.

class NadelnProgress {
  const NadelnProgress({
    required this.earnedCount,
    required this.total,
    required this.label,
  });

  final int earnedCount;
  final int total;
  final String label;

  double get fraction => total == 0 ? 0 : earnedCount / total;

  factory NadelnProgress.fromJson(Map<String, dynamic> json) => NadelnProgress(
        earnedCount: (json['earnedCount'] as num).toInt(),
        total: (json['total'] as num).toInt(),
        label: json['label'] as String,
      );
}

class NadelnCollection {
  const NadelnCollection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String icon;

  factory NadelnCollection.fromJson(Map<String, dynamic> json) =>
      NadelnCollection(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        icon: json['icon'] as String,
      );
}

class NadelnOverview {
  const NadelnOverview({
    required this.infoText,
    required this.progress,
    required this.collections,
  });

  final String infoText;
  final NadelnProgress progress;
  final List<NadelnCollection> collections;

  factory NadelnOverview.fromJson(Map<String, dynamic> json) => NadelnOverview(
        infoText: json['infoText'] as String,
        progress:
            NadelnProgress.fromJson(json['progress'] as Map<String, dynamic>),
        collections: (json['collections'] as List<dynamic>)
            .map((e) => NadelnCollection.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class TierCount {
  const TierCount({required this.tier, required this.count});

  final String tier;
  final int count;

  factory TierCount.fromJson(Map<String, dynamic> json) => TierCount(
        tier: json['tier'] as String,
        count: (json['count'] as num).toInt(),
      );
}

class BundeslandTile {
  const BundeslandTile({
    required this.id,
    required this.name,
    required this.count,
    required this.threshold,
    required this.unlocked,
    this.tier,
  });

  final String id;
  final String name;
  final int count;
  final int threshold;
  final bool unlocked;
  final String? tier; // bronze | silber | gold (null = gesperrt)

  factory BundeslandTile.fromJson(Map<String, dynamic> json) => BundeslandTile(
        id: json['id'] as String,
        name: json['name'] as String,
        count: (json['count'] as num).toInt(),
        threshold: (json['threshold'] as num).toInt(),
        unlocked: json['unlocked'] as bool,
        tier: json['tier'] as String?,
      );
}

class BundeslaenderList {
  const BundeslaenderList({
    required this.subtitle,
    required this.progress,
    required this.tierCounts,
    required this.items,
  });

  final String subtitle;
  final NadelnProgress progress;
  final List<TierCount> tierCounts;
  final List<BundeslandTile> items;

  factory BundeslaenderList.fromJson(Map<String, dynamic> json) =>
      BundeslaenderList(
        subtitle: json['subtitle'] as String,
        progress:
            NadelnProgress.fromJson(json['progress'] as Map<String, dynamic>),
        tierCounts: (json['tierCounts'] as List<dynamic>)
            .map((e) => TierCount.fromJson(e as Map<String, dynamic>))
            .toList(),
        items: (json['items'] as List<dynamic>)
            .map((e) => BundeslandTile.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Stufe {
  const Stufe({
    required this.tier,
    required this.label,
    required this.threshold,
    required this.unlocked,
    this.date,
  });

  final String tier;
  final String label;
  final String threshold;
  final bool unlocked;
  final String? date;

  factory Stufe.fromJson(Map<String, dynamic> json) => Stufe(
        tier: json['tier'] as String,
        label: json['label'] as String,
        threshold: json['threshold'] as String,
        unlocked: json['unlocked'] as bool,
        date: json['date'] as String?,
      );
}

class VisitedPark {
  const VisitedPark({required this.name, required this.subtitle});

  final String name;
  final String subtitle;

  factory VisitedPark.fromJson(Map<String, dynamic> json) => VisitedPark(
        name: json['name'] as String,
        subtitle: json['subtitle'] as String,
      );
}

class BundeslandDetail {
  const BundeslandDetail({
    required this.id,
    required this.name,
    required this.tierLabel,
    required this.description,
    required this.stufen,
    required this.parkCount,
    required this.parks,
    this.tier,
  });

  final String id;
  final String name;
  final String tierLabel;
  final String description;
  final List<Stufe> stufen;
  final int parkCount;
  final List<VisitedPark> parks;
  final String? tier;

  factory BundeslandDetail.fromJson(Map<String, dynamic> json) =>
      BundeslandDetail(
        id: json['id'] as String,
        name: json['name'] as String,
        tierLabel: json['tierLabel'] as String,
        description: json['description'] as String,
        stufen: (json['stufen'] as List<dynamic>)
            .map((e) => Stufe.fromJson(e as Map<String, dynamic>))
            .toList(),
        parkCount: (json['parkCount'] as num).toInt(),
        parks: (json['parks'] as List<dynamic>)
            .map((e) => VisitedPark.fromJson(e as Map<String, dynamic>))
            .toList(),
        tier: json['tier'] as String?,
      );
}

class EigenschaftTile {
  const EigenschaftTile({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.goal,
    required this.icon,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String subtitle;
  final int count;
  final int goal;
  final String icon;
  final bool unlocked;

  factory EigenschaftTile.fromJson(Map<String, dynamic> json) => EigenschaftTile(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        count: (json['count'] as num).toInt(),
        goal: (json['goal'] as num).toInt(),
        icon: json['icon'] as String,
        unlocked: json['unlocked'] as bool,
      );
}

class EigenschaftenList {
  const EigenschaftenList({
    required this.subtitle,
    required this.progress,
    required this.items,
  });

  final String subtitle;
  final NadelnProgress progress;
  final List<EigenschaftTile> items;

  factory EigenschaftenList.fromJson(Map<String, dynamic> json) =>
      EigenschaftenList(
        subtitle: json['subtitle'] as String,
        progress:
            NadelnProgress.fromJson(json['progress'] as Map<String, dynamic>),
        items: (json['items'] as List<dynamic>)
            .map((e) => EigenschaftTile.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class MomentTile {
  const MomentTile({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.unlocked,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String status;
  final bool unlocked;
  final String icon;

  factory MomentTile.fromJson(Map<String, dynamic> json) => MomentTile(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        status: json['status'] as String,
        unlocked: json['unlocked'] as bool,
        icon: json['icon'] as String,
      );
}

class MomenteList {
  const MomenteList({
    required this.subtitle,
    required this.progress,
    required this.items,
  });

  final String subtitle;
  final NadelnProgress progress;
  final List<MomentTile> items;

  factory MomenteList.fromJson(Map<String, dynamic> json) => MomenteList(
        subtitle: json['subtitle'] as String,
        progress:
            NadelnProgress.fromJson(json['progress'] as Map<String, dynamic>),
        items: (json['items'] as List<dynamic>)
            .map((e) => MomentTile.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
