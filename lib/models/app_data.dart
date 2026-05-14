import 'category_item.dart';

class AppData {
  List<CategoryItem> categories;

  AppData({
    required this.categories,
  });

  Map<String, dynamic> toJson() {
    return {
      "categories": categories.map((c) => c.toJson()).toList(),
    };
  }

  factory AppData.fromJson(Map<String, dynamic> json) {
    return AppData(
      categories: (json["categories"] as List? ?? [])
          .map((e) => CategoryItem.fromJson(e))
          .toList(),
    );
  }
}