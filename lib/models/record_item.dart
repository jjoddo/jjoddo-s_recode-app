class RecordItem {
  String title;
  String content;
  List<String> tags;
  String? imagePath;

  RecordItem({
    required this.title,
    required this.content,
    required this.tags,
    this.imagePath,
  });

  Map<String, dynamic> toJson() {
    return {
      "title": title,
      "content": content,
      "tags": tags,
      "imagePath": imagePath,
    };
  }

  factory RecordItem.fromJson(Map<String, dynamic> json) {
    return RecordItem(
      title: json["title"] ?? "",
      content: json["content"] ?? "",
      tags: List<String>.from(json["tags"] ?? []),
      imagePath: json["imagePath"],
    );
  }
}