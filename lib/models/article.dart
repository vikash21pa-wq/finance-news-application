class ArticleSource {
  final String? id;
  final String name;

  const ArticleSource({this.id, required this.name});

  factory ArticleSource.fromJson(Map<String, dynamic> json) => ArticleSource(
        id: json['id'] as String?,
        name: (json['name'] as String?) ?? 'Unknown',
      );
}

class Article {
  final ArticleSource source;
  final String? author;
  final String title;
  final String? description;
  final String url;
  final String? urlToImage;
  final DateTime publishedAt;
  final String? content;

  const Article({
    required this.source,
    this.author,
    required this.title,
    this.description,
    required this.url,
    this.urlToImage,
    required this.publishedAt,
    this.content,
  });

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        source: ArticleSource.fromJson(
          (json['source'] as Map<String, dynamic>?) ?? {'name': 'Unknown'},
        ),
        author: json['author'] as String?,
        title: (json['title'] as String?) ?? '',
        description: json['description'] as String?,
        url: (json['url'] as String?) ?? '',
        urlToImage: json['urlToImage'] as String?,
        publishedAt: DateTime.tryParse(
              (json['publishedAt'] as String?) ?? '',
            ) ??
            DateTime.now(),
        content: json['content'] as String?,
      );
}
