// Datenmodelle für den Analysen-Tab.

/// Live-Erzeugung Deutschland (`/analysen/live`).
class LiveErzeugung {
  const LiveErzeugung({
    required this.subtitle,
    required this.gaugeValue,
    required this.gaugeUnit,
    required this.gaugeFraction,
    required this.capacityLabel,
    required this.consumptionValue,
    required this.consumptionSub,
    required this.today,
    required this.currentIndex,
    required this.todayMax,
    required this.currentTooltip,
    required this.yLabels,
    required this.xLabels,
    required this.chartUnit,
    required this.priceValue,
    required this.priceUnit,
    required this.priceReduction,
    required this.priceBodyPre,
    required this.priceDisclaimer,
  });

  final String subtitle;
  final String gaugeValue;
  final String gaugeUnit;
  final double gaugeFraction;
  final String capacityLabel;
  final String consumptionValue;
  final String consumptionSub;
  final List<double> today;
  final int currentIndex;
  final double todayMax;
  final String currentTooltip;
  final List<String> yLabels;
  final List<String> xLabels;
  final String chartUnit;
  final String priceValue;
  final String priceUnit;
  final String priceReduction;
  final String priceBodyPre;
  final String priceDisclaimer;

  factory LiveErzeugung.fromJson(Map<String, dynamic> json) => LiveErzeugung(
        subtitle: json['subtitle'] as String,
        gaugeValue: json['gaugeValue'] as String,
        gaugeUnit: json['gaugeUnit'] as String,
        gaugeFraction: (json['gaugeFraction'] as num).toDouble(),
        capacityLabel: json['capacityLabel'] as String,
        consumptionValue: json['consumptionValue'] as String,
        consumptionSub: json['consumptionSub'] as String,
        today: (json['today'] as List<dynamic>)
            .map((e) => (e as num).toDouble())
            .toList(),
        currentIndex: (json['currentIndex'] as num).toInt(),
        todayMax: (json['todayMax'] as num).toDouble(),
        currentTooltip: json['currentTooltip'] as String,
        yLabels: (json['yLabels'] as List<dynamic>).cast<String>(),
        xLabels: (json['xLabels'] as List<dynamic>).cast<String>(),
        chartUnit: json['chartUnit'] as String,
        priceValue: json['priceValue'] as String,
        priceUnit: json['priceUnit'] as String,
        priceReduction: json['priceReduction'] as String,
        priceBodyPre: json['priceBodyPre'] as String,
        priceDisclaimer: json['priceDisclaimer'] as String,
      );
}

/// Ein „Wachstumssieger" (Bundesland-Balken) im Ausbau-Zeitstrahl.
class GrowthLeader {
  const GrowthLeader({
    required this.region,
    required this.label,
    required this.fraction,
    required this.highlight,
  });

  final String region;
  final String label; // "+2,8 GW"
  final double fraction; // 0..1
  final bool highlight;

  factory GrowthLeader.fromJson(Map<String, dynamic> json) => GrowthLeader(
        region: json['region'] as String,
        label: json['label'] as String,
        fraction: (json['fraction'] as num).toDouble(),
        highlight: json['highlight'] as bool,
      );
}

/// Ausbau-Zeitstrahl (`/analysen/ausbau`).
class AusbauZeitstrahl {
  const AusbauZeitstrahl({
    required this.subtitle,
    required this.totalGw,
    required this.totalSub,
    required this.yearly,
    required this.yearlyMax,
    required this.yearLabels,
    required this.cumulative,
    required this.leaders,
  });

  final String subtitle;
  final String totalGw;
  final String totalSub;
  final List<double> yearly;
  final double yearlyMax;
  final List<String> yearLabels;
  final List<double> cumulative;
  final List<GrowthLeader> leaders;

  factory AusbauZeitstrahl.fromJson(Map<String, dynamic> json) => AusbauZeitstrahl(
        subtitle: json['subtitle'] as String,
        totalGw: json['totalGw'] as String,
        totalSub: json['totalSub'] as String,
        yearly: (json['yearly'] as List<dynamic>)
            .map((e) => (e as num).toDouble())
            .toList(),
        yearlyMax: (json['yearlyMax'] as num).toDouble(),
        yearLabels: (json['yearLabels'] as List<dynamic>).cast<String>(),
        cumulative: (json['cumulative'] as List<dynamic>)
            .map((e) => (e as num).toDouble())
            .toList(),
        leaders: (json['leaders'] as List<dynamic>)
            .map((e) => GrowthLeader.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Eine Zeile in der Bürgerenergie-Aufschlüsselung.
class OwnershipSlice {
  const OwnershipSlice({
    required this.name,
    required this.anlagen,
    required this.percent,
    required this.color,
  });

  final String name;
  final String anlagen; // "4.234 Anlagen"
  final String percent; // "14 %"
  final String color; // green | lightGreen | blue | brown | grey

  factory OwnershipSlice.fromJson(Map<String, dynamic> json) => OwnershipSlice(
        name: json['name'] as String,
        anlagen: json['anlagen'] as String,
        percent: json['percent'] as String,
        color: json['color'] as String,
      );
}

/// Bürgerenergie-Anteil (`/analysen/buergerenergie`).
class BuergerenergieAnteil {
  const BuergerenergieAnteil({
    required this.subtitle,
    required this.donutFraction,
    required this.centerValue,
    required this.centerSub,
    required this.summaryValue,
    required this.summaryText,
    required this.breakdown,
    required this.funFactPre,
    required this.funFactBold,
    required this.funFactRest,
    required this.funFactSource,
  });

  final String subtitle;
  final double donutFraction;
  final String centerValue;
  final String centerSub;
  final String summaryValue;
  final String summaryText;
  final List<OwnershipSlice> breakdown;
  final String funFactPre;
  final String funFactBold;
  final String funFactRest;
  final String funFactSource;

  factory BuergerenergieAnteil.fromJson(Map<String, dynamic> json) =>
      BuergerenergieAnteil(
        subtitle: json['subtitle'] as String,
        donutFraction: (json['donutFraction'] as num).toDouble(),
        centerValue: json['centerValue'] as String,
        centerSub: json['centerSub'] as String,
        summaryValue: json['summaryValue'] as String,
        summaryText: json['summaryText'] as String,
        breakdown: (json['breakdown'] as List<dynamic>)
            .map((e) => OwnershipSlice.fromJson(e as Map<String, dynamic>))
            .toList(),
        funFactPre: json['funFactPre'] as String,
        funFactBold: json['funFactBold'] as String,
        funFactRest: json['funFactRest'] as String,
        funFactSource: json['funFactSource'] as String,
      );
}

/// Ein Vorteil im „Warum sich das lohnt"-Block (Mit-Investieren).
class InvestBenefit {
  const InvestBenefit({
    required this.icon,
    required this.title,
    required this.desc,
  });

  final String icon; // euro | home | people | globe | shield
  final String title;
  final String desc;

  factory InvestBenefit.fromJson(Map<String, dynamic> json) => InvestBenefit(
        icon: json['icon'] as String,
        title: json['title'] as String,
        desc: json['desc'] as String,
      );
}

/// Ein Bürgerinvestitions-Projekt (Mit-Investieren).
class InvestProject {
  const InvestProject({
    required this.type,
    required this.status,
    required this.name,
    required this.location,
    required this.raised,
    required this.goal,
    required this.percentLabel,
    required this.fraction,
    required this.minInvest,
    required this.yieldPa,
    required this.members,
    required this.waitlist,
  });

  final String type;
  final String status;
  final String name;
  final String location;
  final String raised;
  final String goal;
  final String percentLabel;
  final double fraction;
  final String minInvest;
  final String yieldPa;
  final String members;
  final bool waitlist;

  factory InvestProject.fromJson(Map<String, dynamic> json) => InvestProject(
        type: json['type'] as String,
        status: json['status'] as String,
        name: json['name'] as String,
        location: json['location'] as String,
        raised: json['raised'] as String,
        goal: json['goal'] as String,
        percentLabel: json['percentLabel'] as String,
        fraction: (json['fraction'] as num).toDouble(),
        minInvest: json['minInvest'] as String,
        yieldPa: json['yieldPa'] as String,
        members: json['members'] as String,
        waitlist: json['waitlist'] as bool,
      );
}

/// Mit-Investieren (`/analysen/investieren`).
class InvestData {
  const InvestData({
    required this.subtitle,
    required this.infoTitle,
    required this.infoBody,
    required this.benefits,
    required this.filters,
    required this.projectsLabel,
    required this.sortLabel,
    required this.projects,
  });

  final String subtitle;
  final String infoTitle;
  final String infoBody;
  final List<InvestBenefit> benefits;
  final List<String> filters;
  final String projectsLabel;
  final String sortLabel;
  final List<InvestProject> projects;

  factory InvestData.fromJson(Map<String, dynamic> json) => InvestData(
        subtitle: json['subtitle'] as String,
        infoTitle: json['infoTitle'] as String,
        infoBody: json['infoBody'] as String,
        benefits: (json['benefits'] as List<dynamic>)
            .map((e) => InvestBenefit.fromJson(e as Map<String, dynamic>))
            .toList(),
        filters: (json['filters'] as List<dynamic>).cast<String>(),
        projectsLabel: json['projectsLabel'] as String,
        sortLabel: json['sortLabel'] as String,
        projects: (json['projects'] as List<dynamic>)
            .map((e) => InvestProject.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Ein Hersteller in der Hersteller-Landschaft.
class Manufacturer {
  const Manufacturer({
    required this.name,
    required this.percent,
    required this.gw,
    required this.weight,
    required this.color,
  });

  final String name;
  final String percent;
  final String gw;
  final int weight; // Flex-Gewicht im Stacked-Balken
  final String color; // green | lightGreen | blue | gold | brown | grey

  factory Manufacturer.fromJson(Map<String, dynamic> json) => Manufacturer(
        name: json['name'] as String,
        percent: json['percent'] as String,
        gw: json['gw'] as String,
        weight: (json['weight'] as num).toInt(),
        color: json['color'] as String,
      );
}

/// Ein häufiger Anlagentyp (Modell) in der Hersteller-Landschaft.
class TurbineType {
  const TurbineType({
    required this.name,
    required this.count,
    required this.gw,
    required this.color,
  });

  final String name; // "E-70 E4"
  final String count; // "1.241"
  final String gw; // "2,7 GW"
  final String color; // Farbe des Herstellers (green | lightGreen | ...)

  factory TurbineType.fromJson(Map<String, dynamic> json) => TurbineType(
        name: json['name'] as String,
        count: json['count'] as String,
        gw: json['gw'] as String,
        color: json['color'] as String,
      );
}

/// Eine Leistungsklasse (MW-Band) in der Hersteller-Landschaft.
class PowerClass {
  const PowerClass({
    required this.label,
    required this.count,
    required this.percent,
    required this.fraction,
  });

  final String label; // "2 – 4 MW"
  final String count; // "16.426"
  final String percent; // "51 %"
  final double fraction; // 0..1 (Balkenlänge relativ zur größten Klasse)

  factory PowerClass.fromJson(Map<String, dynamic> json) => PowerClass(
        label: json['label'] as String,
        count: json['count'] as String,
        percent: json['percent'] as String,
        fraction: (json['fraction'] as num).toDouble(),
      );
}

/// Hersteller-Landschaft (`/analysen/hersteller`).
class HerstellerLandschaft {
  const HerstellerLandschaft({
    required this.subtitle,
    required this.bandLabel,
    required this.manufacturers,
    required this.types,
    required this.powerClasses,
  });

  final String subtitle;
  final String bandLabel;
  final List<Manufacturer> manufacturers;
  final List<TurbineType> types;
  final List<PowerClass> powerClasses;

  factory HerstellerLandschaft.fromJson(Map<String, dynamic> json) =>
      HerstellerLandschaft(
        subtitle: json['subtitle'] as String,
        bandLabel: json['bandLabel'] as String,
        manufacturers: (json['manufacturers'] as List<dynamic>)
            .map((e) => Manufacturer.fromJson(e as Map<String, dynamic>))
            .toList(),
        types: (json['types'] as List<dynamic>)
            .map((e) => TurbineType.fromJson(e as Map<String, dynamic>))
            .toList(),
        powerClasses: (json['powerClasses'] as List<dynamic>)
            .map((e) => PowerClass.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Eine Dashboard-Kachel im Analysen-Hub.
class DashboardCard {
  const DashboardCard({
    required this.value,
    required this.sub,
    required this.title,
    required this.desc,
    required this.color,
    required this.source,
    this.route,
  });

  final String value;
  final String sub;
  final String title;
  final String desc;
  final String color; // white | brown | lightGreen | blue
  final String source; // MaStR | Live-API
  final String? route; // Sub-Route unter /analysen oder null

  factory DashboardCard.fromJson(Map<String, dynamic> json) => DashboardCard(
        value: json['value'] as String,
        sub: json['sub'] as String,
        title: json['title'] as String,
        desc: json['desc'] as String,
        color: json['color'] as String,
        source: json['source'] as String,
        route: json['route'] as String?,
      );
}

/// Daten des Analysen-Hubs (`/analysen/hub`).
class AnalyticsHub {
  const AnalyticsHub({
    required this.totalGw,
    required this.trendLabel,
    required this.sparkline,
    required this.cards,
  });

  final String totalGw; // "71,2 GW"
  final String trendLabel; // "+17 % vs. Vorjahr"
  final List<double> sparkline;
  final List<DashboardCard> cards;

  factory AnalyticsHub.fromJson(Map<String, dynamic> json) => AnalyticsHub(
        totalGw: json['totalGw'] as String,
        trendLabel: json['trendLabel'] as String,
        sparkline: (json['sparkline'] as List<dynamic>)
            .map((e) => (e as num).toDouble())
            .toList(),
        cards: (json['cards'] as List<dynamic>)
            .map((e) => DashboardCard.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
