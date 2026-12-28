class NewsArticle {
  final String id;
  final String title;
  final String summary;
  final String content;
  final String? imageUrl;
  final String category;
  final String? author;
  final DateTime? publishedAt;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.category,
    this.imageUrl,
    this.author,
    this.publishedAt,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) => NewsArticle(
    id: json['id'].toString(),
    title: json['title']?.toString() ?? '',
    summary: json['summary']?.toString() ?? '',
    content: json['content']?.toString() ?? '',
    imageUrl: json['imageUrl']?.toString(),
    category: json['category']?.toString() ?? '',
    author: json['author']?.toString(),
    publishedAt: json['publishedAt'] == null
        ? null
        : DateTime.tryParse(json['publishedAt'].toString()),
  );
}
