class LegalDocument {
  final String id;
  final String slug;
  final String title;
  final String content; // HTML content
  final DateTime created;
  final DateTime updated;
  final String? collectionId;
  final String? collectionName;

  const LegalDocument({
    required this.id,
    required this.slug,
    required this.title,
    required this.content,
    required this.created,
    required this.updated,
    this.collectionId,
    this.collectionName,
  });

  factory LegalDocument.fromJson(Map<String, dynamic> json) {
    return LegalDocument(
      id: json['id'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      created: DateTime.parse(json['created'] as String),
      updated: DateTime.parse(json['updated'] as String),
      collectionId: json['collectionId'] as String?,
      collectionName: json['collectionName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'title': title,
      'content': content,
      'created': created.toIso8601String(),
      'updated': updated.toIso8601String(),
      if (collectionId != null) 'collectionId': collectionId,
      if (collectionName != null) 'collectionName': collectionName,
    };
  }
}
