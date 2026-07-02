// Datenmodelle für den Infos-&-Funfacts-Screen (`GET /infos/overview`).

class Funfact {
  const Funfact({
    required this.number,
    required this.title,
    required this.body,
  });

  final String number; // z.B. "FUNFACT #042"
  final String title;
  final String body;

  factory Funfact.fromJson(Map<String, dynamic> json) => Funfact(
        number: json['number'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
      );
}

class FaqArticle {
  const FaqArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.readMinutes,
  });

  final String id;
  final String title;
  final String category; // Mythen, Technik, Natur, Wirtschaft
  final int readMinutes;

  factory FaqArticle.fromJson(Map<String, dynamic> json) => FaqArticle(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        readMinutes: (json['readMinutes'] as num).toInt(),
      );
}

class InfosOverview {
  const InfosOverview({required this.funfact, required this.articles});

  final Funfact funfact;
  final List<FaqArticle> articles;

  factory InfosOverview.fromJson(Map<String, dynamic> json) => InfosOverview(
        funfact: Funfact.fromJson(json['funfact'] as Map<String, dynamic>),
        articles: (json['articles'] as List<dynamic>)
            .map((e) => FaqArticle.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
