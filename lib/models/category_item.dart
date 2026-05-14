import 'sub_category.dart';

class CategoryItem {
  String name;
  List<SubCategory> subCategories;

  CategoryItem({
    required this.name,
    required this.subCategories,
  });

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "subCategories": subCategories.map((s) => s.toJson()).toList(),
    };
  }

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      name: json["name"] ?? "",
      subCategories: (json["subCategories"] as List? ?? [])
          .map((e) => SubCategory.fromJson(e))
          .toList(),
    );
  }
}