class News {
  final int id;
  final String title;
  final String body;
  final String imageUrl;
  final DateTime publishedDate;
  bool isFavorite;

  News({
    required this.id,
    required this.title,
    required this.body,
    required this.imageUrl,
    required this.publishedDate,
    this.isFavorite = false,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      // JSONPlaceholder doesn't have images, so we use a placeholder image
      imageUrl: 'https://picsum.photos/id/${json['id']}/400/200',
      publishedDate: DateTime.now().subtract(Duration(days: json['id'])),
    );
  }
}
