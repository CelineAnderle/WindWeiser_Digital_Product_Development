// Datenmodell für den Artikel-Detailscreen (`GET /infos/articles/{id}`).

/// Ein Inhaltsblock eines Artikels. Über [type] entscheidet der Screen, wie
/// der Block dargestellt wird.
class ContentBlock {
  const ContentBlock({
    required this.type,
    this.text,
    this.items = const [],
  });

  /// lead · heading · paragraph · bullets · fazit
  final String type;
  final String? text; // für lead/heading/paragraph/fazit
  final List<String> items; // für bullets

  factory ContentBlock.fromJson(Map<String, dynamic> json) => ContentBlock(
        type: json['type'] as String,
        text: json['text'] as String?,
        items: (json['items'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
      );
}

class InfoArticle {
  const InfoArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.readMinutes,
    required this.blocks,
    required this.sourceLabel,
    required this.sourceUrl,
  });

  final String id;
  final String title;
  final String category; // Mythen, Technik, Natur, Wirtschaft
  final int readMinutes;
  final List<ContentBlock> blocks;
  final String sourceLabel;
  final String sourceUrl;

  factory InfoArticle.fromJson(Map<String, dynamic> json) => InfoArticle(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        readMinutes: (json['readMinutes'] as num).toInt(),
        blocks: (json['blocks'] as List<dynamic>)
            .map((e) => ContentBlock.fromJson(e as Map<String, dynamic>))
            .toList(),
        sourceLabel: json['sourceLabel'] as String,
        sourceUrl: json['sourceUrl'] as String,
      );
}
