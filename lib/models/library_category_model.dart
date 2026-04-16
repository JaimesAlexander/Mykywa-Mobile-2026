class LibraryCategoryModel {
  final String id;
  final String? parentId;
  final String cropId;
  final String title;
  final String? iconUrl;
  final String? iconEmoji;
  final String? description;
  final int sortOrder;

  LibraryCategoryModel({
    required this.id,
    this.parentId,
    required this.cropId,
    required this.title,
    this.iconUrl,
    this.iconEmoji,
    this.description,
    this.sortOrder = 0,
  });

  factory LibraryCategoryModel.fromJson(Map<String, dynamic> json) {
    return LibraryCategoryModel(
      id: json['id'] as String,
      parentId: json['parentId'] as String?,
      cropId: json['cropId'] as String,
      title: json['title'] as String,
      iconUrl: json['iconUrl'] as String?,
      iconEmoji: json['iconEmoji'] as String?,
      description: json['description'] as String?,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'parentId': parentId,
        'cropId': cropId,
        'title': title,
        'iconUrl': iconUrl,
        'iconEmoji': iconEmoji,
        'description': description,
        'sortOrder': sortOrder,
      };

  bool get isRoot => parentId == null || parentId!.isEmpty;
}
