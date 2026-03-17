class Document {
  final int id;
  final String title;
  final String description;
  final String fileType;
  final String fileSize;
  final String category;
  final String downloadUrl;
  final DateTime createdAt;
  bool isDownloaded;

  Document({
    required this.id,
    required this.title,
    required this.description,
    required this.fileType,
    required this.fileSize,
    required this.category,
    required this.downloadUrl,
    required this.createdAt,
    this.isDownloaded = false,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      fileType: json['file_type'] ?? json['fileType'] ?? '',
      fileSize: json['file_size'] ?? json['fileSize'] ?? '',
      category: json['category'] ?? '',
      downloadUrl: json['download_url'] ?? json['downloadUrl'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      isDownloaded: json['is_downloaded'] == true || json['isDownloaded'] == true,
    );
  }
}
