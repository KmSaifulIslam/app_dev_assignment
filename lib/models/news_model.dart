class NewsModel {
  final String id;
  final String title;
  final String details;
  final String mediaType;
  final String link;
  final String authorName;
  final String providerName;
  final String createdAt;
  final List<String> images;
  final String? videoUrl;

  NewsModel({
    required this.id,
    required this.title,
    required this.details,
    required this.mediaType,
    required this.link,
    required this.authorName,
    required this.providerName,
    required this.createdAt,
    required this.images,
    this.videoUrl,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      id: json["id"],
      title: json["title"],
      details: json["details"],
      mediaType: json["media_type"],
      link: json["link"],
      authorName: json["author_name"],
      providerName: json["provider_name"],
      createdAt: json["created_at"],
      images: (json["images"] as List).map((e) => e["location"].toString()).toList(),
      videoUrl: json["video_url"],
    );
  }
}
