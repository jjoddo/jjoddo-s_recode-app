import 'record_item.dart';

class SubCategory {
  String name;
  List<String> mainTags;
  Map<String, List<RecordItem>> recordsByTag;

  SubCategory(
    this.name,
    this.mainTags, {
    Map<String, List<RecordItem>>? recordsByTag,
  }) : recordsByTag = recordsByTag ?? {};

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "mainTags": mainTags,
      "recordsByTag": recordsByTag.map(
        (key, value) => MapEntry(
          key,
          value.map((r) => r.toJson()).toList(),
        ),
      ),
    };
  }

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    final rawRecords = json["recordsByTag"] as Map? ?? {};

    return SubCategory(
      json["name"] ?? "",
      List<String>.from(json["mainTags"] ?? []),
      recordsByTag: rawRecords.map(
        (key, value) => MapEntry(
          key.toString(),
          (value as List? ?? [])
              .map((e) => RecordItem.fromJson(e))
              .toList(),
        ),
      ),
    );
  }
}