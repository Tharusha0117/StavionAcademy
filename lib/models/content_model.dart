class ContentModel {
  final String id;
  final String title;
  final String description;
  final String type; // 'pdf', 'video', 'link'
  final String url;

  ContentModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.url,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'type': type,
      'url': url,
    };
  }

  factory ContentModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ContentModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      type: data['type'] ?? 'pdf',
      url: data['url'] ?? '',
    );
  }
}